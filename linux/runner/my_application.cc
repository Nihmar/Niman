#include "my_application.h"

#include <csignal>
#include <cstring>

#include <gio/gio.h>
#include <gio/gunixfdlist.h>
#include <glib-unix.h>
#include <unistd.h>

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "clipboard_html.h"
#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  // The window's drop target (#224): GDK reads the drop here, Dart opens
  // or imports what it names.
  FlMethodChannel* drop_channel;
  gboolean drag_over;
  // The clipboard's HTML for Paste as Markdown (#531).
  FlMethodChannel* clipboard_channel;
  // Presenting slides (#534): the idle inhibit that keeps the screen on,
  // and its cookie (0 = none held).
  FlMethodChannel* screen_channel;
  GtkWindow* window;
  guint idle_cookie;
  // A session end (#1494): `niman/session` asks Dart to write the unsaved
  // notes; logind's shutdown inhibitor and the terminating signals are what
  // ask it.
  FlMethodChannel* session_channel;
  GDBusConnection* system_bus;
  guint shutdown_subscription;
  // The delay inhibitor logind holds the shutdown back on (-1 = none held).
  int inhibitor_fd;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// niman/screen: `keepOn` true asks the session not to blank the screen or
// lock while slides are presented (#534), false gives that back.
static void screen_method_call(FlMethodChannel* channel, FlMethodCall* call,
                               gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (strcmp(fl_method_call_get_name(call), "keepOn") != 0) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  FlValue* args = fl_method_call_get_args(call);
  const gboolean on = args != nullptr &&
                      fl_value_get_type(args) == FL_VALUE_TYPE_BOOL &&
                      fl_value_get_bool(args);
  if (on && self->idle_cookie == 0) {
    self->idle_cookie =
        gtk_application_inhibit(GTK_APPLICATION(self), self->window,
                                GTK_APPLICATION_INHIBIT_IDLE, "Presenting");
  } else if (!on && self->idle_cookie != 0) {
    gtk_application_uninhibit(GTK_APPLICATION(self), self->idle_cookie);
    self->idle_cookie = 0;
  }
  fl_method_call_respond_success(call, nullptr, nullptr);
}

// How long a session end waits for Dart to write the notes. logind's own
// limit for a delay inhibitor (InhibitDelayMaxSec) is shorter by default; the
// deadline only keeps a note that cannot be written from holding the process
// for good.
static const guint kFlushDeadlineMs = 15000;

typedef void (*SessionFlushDone)(MyApplication* self);

// One `flush` asked of Dart, done once: at its answer, at an error, or at the
// deadline. The deadline does not go through the call's GCancellable: the
// engine completes the call only when Dart answers, so one that never does was
// never cancelled either, and the process stayed.
struct SessionFlush {
  MyApplication* self;
  SessionFlushDone done;
  // 0 once it has passed.
  guint deadline;
};

static gboolean session_flush_deadline(gpointer user_data) {
  SessionFlush* flush = static_cast<SessionFlush*>(user_data);
  flush->deadline = 0;
  g_message("session end: the notes were not confirmed in time");
  // An answer may still come: it frees |flush|.
  flush->done(flush->self);
  return G_SOURCE_REMOVE;
}

static void session_flush_answered(GObject* object, GAsyncResult* result,
                                   gpointer user_data) {
  SessionFlush* flush = static_cast<SessionFlush*>(user_data);
  g_autoptr(GError) error = nullptr;
  g_autoptr(FlMethodResponse) response = fl_method_channel_invoke_method_finish(
      FL_METHOD_CHANNEL(object), result, &error);
  if (error != nullptr) {
    // Dart did not take the call: the session goes on.
    g_message("session end: the notes were not confirmed (%s)",
              error->message);
  }
  MyApplication* self = flush->self;
  if (flush->deadline != 0) {
    g_source_remove(flush->deadline);
    flush->done(self);
  }
  g_free(flush);
  g_object_unref(self);
}

// Asks Dart to write every note with edits not yet on disk, and calls
// |done| once it has answered or the deadline has passed (#1494). The same
// `flush` the Windows runner sends on WM_QUERYENDSESSION (#1364).
static void session_flush(MyApplication* self, SessionFlushDone done) {
  if (self->session_channel == nullptr) {
    done(self);
    return;
  }
  SessionFlush* flush = g_new0(SessionFlush, 1);
  flush->self = MY_APPLICATION(g_object_ref(self));
  flush->done = done;
  flush->deadline =
      g_timeout_add(kFlushDeadlineMs, session_flush_deadline, flush);
  fl_method_channel_invoke_method(self->session_channel, "flush", nullptr,
                                  nullptr, session_flush_answered, flush);
}

// The notes are on disk: let the process end.
static void session_flushed_quit(MyApplication* self) {
  g_application_quit(G_APPLICATION(self));
}

// SIGTERM, SIGHUP or SIGINT: the session manager, a terminal or a kill is
// ending the app without a window close. The notes are written, then the
// application quits as a close would. The handler is one-shot, so a second
// signal ends the process at once, as it always did.
static gboolean session_signal(gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  session_flush(self, session_flushed_quit);
  return G_SOURCE_REMOVE;
}

static void session_inhibit_taken(GObject* object, GAsyncResult* result,
                                  gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  g_autoptr(GError) error = nullptr;
  g_autoptr(GUnixFDList) fds = nullptr;
  g_autoptr(GVariant) reply = g_dbus_connection_call_with_unix_fd_list_finish(
      G_DBUS_CONNECTION(object), &fds, result, &error);
  if (reply != nullptr && fds != nullptr && self->inhibitor_fd < 0) {
    gint index = 0;
    g_variant_get(reply, "(h)", &index);
    self->inhibitor_fd = g_unix_fd_list_get(fds, index, nullptr);
  } else if (error != nullptr) {
    g_message("session end: no shutdown inhibitor (%s)", error->message);
  }
  g_object_unref(self);
}

// Holds logind's shutdown back for a moment (a delay inhibitor, released
// once the notes are written), so a shutdown or a reboot does not kill the
// process before Dart has written the last edits.
static void session_inhibit(MyApplication* self) {
  if (self->system_bus == nullptr || self->inhibitor_fd >= 0) {
    return;
  }
  g_dbus_connection_call_with_unix_fd_list(
      self->system_bus, "org.freedesktop.login1", "/org/freedesktop/login1",
      "org.freedesktop.login1.Manager", "Inhibit",
      g_variant_new("(ssss)", "shutdown", "Niman", "Saving your notes",
                    "delay"),
      G_VARIANT_TYPE("(h)"), G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr,
      session_inhibit_taken, g_object_ref(self));
}

static void session_release_inhibitor(MyApplication* self) {
  if (self->inhibitor_fd >= 0) {
    close(self->inhibitor_fd);
    self->inhibitor_fd = -1;
  }
}

// The notes are on disk: logind may go on.
static void session_flushed_release(MyApplication* self) {
  session_release_inhibitor(self);
}

// logind's PrepareForShutdown(true): the machine is about to shut down or
// reboot. The notes are written and the inhibitor released; on
// PrepareForShutdown(false) — the shutdown was cancelled — it is taken again.
static void session_prepare_for_shutdown(GDBusConnection* connection,
                                         const gchar* sender,
                                         const gchar* object_path,
                                         const gchar* interface_name,
                                         const gchar* signal_name,
                                         GVariant* parameters,
                                         gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  gboolean preparing = FALSE;
  g_variant_get(parameters, "(b)", &preparing);
  if (preparing) {
    session_flush(self, session_flushed_release);
  } else {
    session_inhibit(self);
  }
}

// Starts watching for a session end (#1494), once Dart can be asked.
static void session_watch(MyApplication* self) {
  g_unix_signal_add(SIGTERM, session_signal, self);
  g_unix_signal_add(SIGHUP, session_signal, self);
  g_unix_signal_add(SIGINT, session_signal, self);

  g_autoptr(GError) error = nullptr;
  self->system_bus = g_bus_get_sync(G_BUS_TYPE_SYSTEM, nullptr, &error);
  if (self->system_bus == nullptr) {
    // No logind (a container, a session without systemd): the signals above
    // are all there is.
    g_message("session end: no system bus (%s)", error->message);
    return;
  }
  self->shutdown_subscription = g_dbus_connection_signal_subscribe(
      self->system_bus, "org.freedesktop.login1",
      "org.freedesktop.login1.Manager", "PrepareForShutdown",
      "/org/freedesktop/login1", nullptr, G_DBUS_SIGNAL_FLAGS_NONE,
      session_prepare_for_shutdown, self, nullptr);
  session_inhibit(self);
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Tells Dart what the window's drop target sees.
static void drop_send(MyApplication* self, const gchar* method, FlValue* args) {
  if (self->drop_channel == nullptr) {
    return;
  }
  fl_method_channel_invoke_method(self->drop_channel, method, args, nullptr,
                                  nullptr, nullptr);
}

// Whether the drag is a browser's link rather than files (#531): a
// browser offers a link under the Netscape and Mozilla URL targets beside
// text/uri-list, which a file manager does not. The data itself is only
// handed over on the drop; its targets are known as soon as it enters.
static gboolean drag_is_link(GdkDragContext* context) {
  for (GList* target = gdk_drag_context_list_targets(context);
       target != nullptr; target = target->next) {
    g_autofree gchar* name =
        gdk_atom_name(GDK_POINTER_TO_ATOM(target->data));
    if (g_strcmp0(name, "_NETSCAPE_URL") == 0 ||
        g_strcmp0(name, "text/x-moz-url") == 0) {
      return TRUE;
    }
  }
  return FALSE;
}

// Something is being dragged over the window: the frame Dart draws says a
// drop would be taken, and what it would do with a link.
static gboolean drop_drag_motion(GtkWidget* widget, GdkDragContext* context,
                                 gint x, gint y, guint time,
                                 gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (!self->drag_over) {
    self->drag_over = TRUE;
    g_autoptr(FlValue) args = fl_value_new_map();
    fl_value_set_string_take(args, "link",
                             fl_value_new_bool(drag_is_link(context)));
    drop_send(self, "dragEntered", args);
  }
  // The default handler answers the drag (GTK_DEST_DEFAULT_MOTION), which
  // is what keeps the window a drop destination at all.
  return FALSE;
}

// The drag left the window, or landed on it.
static void drop_drag_leave(GtkWidget* widget, GdkDragContext* context,
                            guint time, gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (!self->drag_over) {
    return;
  }
  self->drag_over = FALSE;
  drop_send(self, "dragExited", nullptr);
}

// The drop's own data: the file URIs it carries, one path each.
//
// Only text/uri-list is asked for (see where the target is set up): the
// portal file-transfer target KDE offers beside it holds a one-time key
// instead of URIs, and a key nothing resolves is what made a drop on
// Wayland look like no drop at all (#224). A URI that is not a file this
// process can read — another host's, or a key that arrived anyway — is
// named in the log and left out of what Dart is handed.
static void drop_data_received(GtkWidget* widget, GdkDragContext* context,
                               gint x, gint y, GtkSelectionData* data,
                               guint info, guint time, gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  self->drag_over = FALSE;

  g_autoptr(FlValue) paths = fl_value_new_list();
  // A web page's address — a link dragged from a browser — goes to the
  // capture instead (#531).
  g_autoptr(FlValue) links = fl_value_new_list();
  g_auto(GStrv) uris = gtk_selection_data_get_uris(data);
  for (gint i = 0; uris != nullptr && uris[i] != nullptr; i++) {
    g_autofree gchar* scheme = g_uri_parse_scheme(uris[i]);
    if (g_strcmp0(scheme, "http") == 0 || g_strcmp0(scheme, "https") == 0) {
      fl_value_append_take(links, fl_value_new_string(uris[i]));
      continue;
    }
    g_autoptr(GFile) file = g_file_new_for_uri(uris[i]);
    g_autofree gchar* path = g_file_get_path(file);
    if (path != nullptr) {
      fl_value_append_take(paths, fl_value_new_string(path));
    } else {
      g_warning("drop: %s is not a local file", uris[i]);
    }
  }
  if (fl_value_get_length(links) > 0) {
    drop_send(self, "dropLinks", links);
    if (fl_value_get_length(paths) == 0) return;
  }
  if (fl_value_get_length(paths) == 0) {
    g_autofree gchar* text = reinterpret_cast<gchar*>(
        gtk_selection_data_get_text(data));
    g_warning("drop: nothing openable in the drop (%s)",
              text != nullptr ? text : "no data");
  }
  drop_send(self, "drop", paths);
  // No gtk_drag_finish() here: the destination's defaults
  // (GTK_DEST_DEFAULT_ALL, where the target is set up) include the drop, so
  // GTK answers the source itself once this handler has returned and the
  // data has been taken. A second finish would answer it twice.
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Niman");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Niman");
  }

  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  // Files and folders dropped on the window (#224): the window is the
  // drop destination, and the paths it takes are handed to Dart over
  // niman/drop.
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->drop_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)), "niman/drop",
      FL_METHOD_CODEC(codec));
  // text/uri-list (and what GDK accepts beside it), never the portal
  // file-transfer target: that one carries a key this runner does not
  // resolve, and taking it is what left a drop on KDE/Wayland with
  // nothing to open (#224).
  gtk_drag_dest_set(GTK_WIDGET(view), GTK_DEST_DEFAULT_ALL, nullptr, 0,
                    GDK_ACTION_COPY);
  gtk_drag_dest_add_uri_targets(GTK_WIDGET(view));
  g_signal_connect(view, "drag-motion", G_CALLBACK(drop_drag_motion), self);
  g_signal_connect(view, "drag-leave", G_CALLBACK(drop_drag_leave), self);
  g_signal_connect(view, "drag-data-received", G_CALLBACK(drop_data_received),
                   self);

  // What a browser copied, as HTML with its page, for Paste as Markdown
  // (#531): read through GTK's clipboard, X11 and Wayland alike.
  self->clipboard_channel = clipboard_html_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)));

  self->window = window;
  self->screen_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)), "niman/screen",
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->screen_channel, screen_method_call, self, nullptr);

  // Writing the notes when the session ends (#1494): the same `flush` over
  // `niman/session` the Windows runner sends (#1364), which the app already
  // answers.
  self->session_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "niman/session", FL_METHOD_CODEC(codec));
  session_watch(self);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  if (self->drop_channel != nullptr) {
    g_object_unref(self->drop_channel);
    self->drop_channel = nullptr;
  }
  if (self->clipboard_channel != nullptr) {
    g_object_unref(self->clipboard_channel);
    self->clipboard_channel = nullptr;
  }
  if (self->screen_channel != nullptr) {
    g_object_unref(self->screen_channel);
    self->screen_channel = nullptr;
  }
  if (self->session_channel != nullptr) {
    g_object_unref(self->session_channel);
    self->session_channel = nullptr;
  }
  if (self->system_bus != nullptr) {
    if (self->shutdown_subscription != 0) {
      g_dbus_connection_signal_unsubscribe(self->system_bus,
                                           self->shutdown_subscription);
      self->shutdown_subscription = 0;
    }
    g_clear_object(&self->system_bus);
  }
  session_release_inhibitor(self);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {
  self->inhibitor_fd = -1;
}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
