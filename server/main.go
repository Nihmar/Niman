// The sync server of Niman: an ordered log of encrypted changes.
// See docs/user/server.md to run it and docs/records/shared-sync-server.md for
// why it is made this way.
package main

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"log/slog"
	"net"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"strings"
	"syscall"
	"time"

	"golang.org/x/crypto/acme/autocert"
)

// version is the app's release this was built with (-ldflags -X main.version).
var version = "dev"

const usage = `niman-server: the sync server of Niman

  niman-server [serve]          run the server
  niman-server backup <folder>  copy the data while the server runs
  niman-server code             a code to open the server's page
  niman-server health           whether the server on this machine answers
  niman-server version

Options of serve (or the environment variable):
`

func env(name, fallback string) string {
	if v := os.Getenv(name); v != "" {
		return v
	}
	return fallback
}

func main() {
	if err := run(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, "niman-server:", err)
		os.Exit(1)
	}
}

func run(args []string) error {
	command := "serve"
	if len(args) > 0 && args[0] != "" && args[0][0] != '-' {
		command, args = args[0], args[1:]
	}
	flags := flag.NewFlagSet("niman-server", flag.ExitOnError)
	flags.Usage = func() {
		fmt.Fprint(flags.Output(), usage)
		flags.PrintDefaults()
	}
	data := flags.String("data", env("NIMAN_DATA", "niman-data"), "the folder of the data (NIMAN_DATA)")
	listen := flags.String("listen", env("NIMAN_LISTEN", ":8484"), "address and port (NIMAN_LISTEN)")
	cert := flags.String("cert", env("NIMAN_CERT", ""), "certificate file, for https (NIMAN_CERT)")
	key := flags.String("key", env("NIMAN_KEY", ""), "its key file (NIMAN_KEY)")
	domain := flags.String("domain", env("NIMAN_DOMAIN", ""), "get a certificate for this name by itself; needs port 443 open; off for none, whatever the page says (NIMAN_DOMAIN)")
	flags.Parse(args)

	switch command {
	case "version":
		fmt.Println(version)
		return nil
	case "health":
		return health(*listen)
	case "serve":
		return serve(*data, *listen, *cert, *key, *domain)
	case "backup", "code":
		if _, err := os.Stat(filepath.Join(*data, "niman.db")); err != nil {
			return fmt.Errorf("no data in %s (-data says where it is)", *data)
		}
		store, err := openStore(*data)
		if err != nil {
			return err
		}
		defer store.close()
		if command == "code" {
			// Left where the running server finds it.
			code := readableCode()
			if err := store.setMeta("page-code", fmt.Sprintf("%d %s", time.Now().Add(10*time.Minute).Unix(), code)); err != nil {
				return err
			}
			fmt.Println(code)
			return nil
		}
		if flags.NArg() != 1 {
			return errors.New("backup needs the folder to copy to")
		}
		return store.backup(context.Background(), flags.Arg(0))
	}
	flags.Usage()
	return fmt.Errorf("unknown command %q", command)
}

// health asks the server on this machine whether it is there. One on https
// answers a plain request too, saying what it wants: that is enough, and needs
// no name to look its certificate up by.
func health(listen string) error {
	host, port, err := net.SplitHostPort(listen)
	if err != nil {
		return err
	}
	if ip := net.ParseIP(host); host == "" || ip != nil && ip.IsUnspecified() {
		host = "127.0.0.1"
	}
	client := http.Client{Timeout: 5 * time.Second}
	r, err := client.Get("http://" + net.JoinHostPort(host, port) + "/v1/info")
	if err != nil {
		return err
	}
	defer r.Body.Close()
	said, _ := io.ReadAll(io.LimitReader(r.Body, 1<<10))
	if r.StatusCode != 200 && !strings.Contains(string(said), "HTTPS server") {
		return fmt.Errorf("answered %d", r.StatusCode)
	}
	return nil
}

func serve(data, listen, cert, key, domain string) error {
	log := slog.New(slog.NewTextHandler(os.Stderr, nil))
	store, err := openStore(data)
	if err != nil {
		return err
	}
	defer store.close()
	server := newServer(store, log)
	// What the command says goes before what was written in the page, so that a
	// name that does not work can be taken back.
	switch {
	case domain == "off":
		domain = ""
	case domain == "" && cert == "":
		domain = server.setting("domain")
	}
	switch {
	case domain != "":
		server.secure = "domain"
	case cert != "":
		server.secure = "certificate"
	}
	code, err := store.setupCode()
	if err != nil {
		return err
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	go server.plain.run(ctx)
	go server.chores(ctx)

	web := &http.Server{Handler: server.handler(), ReadHeaderTimeout: 15 * time.Second,
		IdleTimeout: 2 * time.Minute, MaxHeaderBytes: 32 << 10,
		BaseContext: func(net.Listener) context.Context { return ctx }}
	l, err := net.Listen("tcp", listen)
	if err != nil {
		return err
	}
	fmt.Printf("niman-server %s, on %s, data in %s\n", version, l.Addr(), data)
	if code != "" {
		fmt.Printf("\n  Setup code: %s\n\n  Enter it in Niman, with the address of this server, to become its owner.\n\n", code)
	}
	ended := make(chan error, 1)
	go func() {
		switch {
		case domain != "":
			m := &autocert.Manager{Prompt: autocert.AcceptTOS, HostPolicy: autocert.HostWhitelist(domain),
				Cache: autocert.DirCache(filepath.Join(data, "certificates"))}
			web.TLSConfig = m.TLSConfig()
			ended <- web.ServeTLS(l, "", "")
		case cert != "":
			ended <- web.ServeTLS(l, cert, key)
		default:
			ended <- web.Serve(l)
		}
	}()
	select {
	case err := <-ended:
		return err
	case <-ctx.Done():
	}
	wait, done := context.WithTimeout(context.Background(), 10*time.Second)
	defer done()
	return web.Shutdown(wait)
}
