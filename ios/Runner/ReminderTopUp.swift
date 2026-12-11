import BackgroundTasks
import Flutter
import UIKit

/// The reminders' background top-up on iOS (#1490).
///
/// The system keeps the 64 most recent notifications an app schedules, so a
/// library with more reminders than that keeps the soonest, and the window
/// moves on only when the app reconciles. A `BGAppRefreshTask` runs that
/// reconciliation with the app closed: the system grants one when it sees
/// fit (best effort, never exactly when asked), the task starts a headless
/// engine at `reminderTopUpMain` (lib/src/todo/reminder_top_up_entry.dart),
/// and the engine tells it over `niman/topup` when it is done.
///
/// The app records the library the alarms belong to over the same channel
/// (`record`, as JSON; null forgets it). With none recorded no reminder is
/// wanted, no task is asked for, and one that runs finds nothing to do.
final class ReminderTopUp {
  /// Where the recorded state lives.
  private static let stateKey = "niman.reminders_topup"

  /// How long after a run, or after the app is left, the next one may begin.
  private static let interval: TimeInterval = 12 * 60 * 60

  /// The task's identifier: the bundle's own, so the beta (`.beta`) and the
  /// official app each have theirs (Info.plist permits it).
  static var identifier: String {
    "\(Bundle.main.bundleIdentifier ?? "dev.niman.niman").reminders-topup"
  }

  /// The headless engine of the run in flight.
  private static var engine: FlutterEngine?

  /// Registers the task's launch handler, and asks for a run whenever the
  /// app is left. Called from `application(_:didFinishLaunchingWithOptions:)`:
  /// a launch handler registered later is refused.
  static func register() {
    // On the main queue: the engine the run starts is the main thread's.
    BGTaskScheduler.shared.register(forTaskWithIdentifier: identifier, using: DispatchQueue.main) {
      task in
      guard let task = task as? BGAppRefreshTask else {
        task.setTaskCompleted(success: false)
        return
      }
      run(task)
    }
    NotificationCenter.default.addObserver(
      forName: UIScene.didEnterBackgroundNotification, object: nil, queue: .main
    ) { _ in schedule() }
  }

  /// Asks for the next run, or withdraws the request when no reminder is
  /// wanted.
  static func schedule() {
    guard UserDefaults.standard.string(forKey: stateKey) != nil else {
      BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: identifier)
      return
    }
    let request = BGAppRefreshTaskRequest(identifier: identifier)
    request.earliestBeginDate = Date(timeIntervalSinceNow: interval)
    try? BGTaskScheduler.shared.submit(request)
  }

  /// Answers `niman/topup` on [messenger]: the state Dart records and reads,
  /// and, for the headless engine, [onDone] when the top-up has finished.
  static func attach(messenger: FlutterBinaryMessenger, onDone: (() -> Void)? = nil) {
    let channel = FlutterMethodChannel(name: "niman/topup", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "record":
        if let state = call.arguments as? String {
          UserDefaults.standard.set(state, forKey: ReminderTopUp.stateKey)
        } else {
          UserDefaults.standard.removeObject(forKey: ReminderTopUp.stateKey)
        }
        result(nil)
        schedule()
      case "read":
        result(UserDefaults.standard.string(forKey: ReminderTopUp.stateKey))
      case "done":
        result(nil)
        onDone?()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// One run: the next one is asked for first, so a run that is cut short
  /// still leaves a request behind.
  private static func run(_ task: BGAppRefreshTask) {
    schedule()
    let engine = FlutterEngine(
      name: "niman_reminders_topup", project: nil, allowHeadlessExecution: true)
    self.engine = engine
    var finished = false
    func finish(success: Bool) {
      guard !finished else { return }
      finished = true
      engine.destroyContext()
      self.engine = nil
      task.setTaskCompleted(success: success)
    }
    // The system calls it on a queue of its own; the engine is destroyed on
    // the main one, and `finish` ends the task once however it is reached.
    task.expirationHandler = { DispatchQueue.main.async { finish(success: false) } }
    attach(messenger: engine.binaryMessenger, onDone: { finish(success: true) })
    let started = engine.run(
      withEntrypoint: "reminderTopUpMain",
      libraryURI: "package:niman/src/todo/reminder_top_up_entry.dart")
    guard started else {
      finish(success: false)
      return
    }
    GeneratedPluginRegistrant.register(with: engine)
  }
}
