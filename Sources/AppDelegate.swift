import UIKit
import CoreLocation

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = KeeperViewController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

/// Keeps a continuous CoreLocation session alive so iOS keeps the accessory (iAP2) location
/// subscription open. While the subscription exists, the injected coordinate survives app switches,
/// the lock screen and an idle phone; closing it would hand location back to Wi-Fi/cellular.
final class KeeperViewController: UIViewController, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let stateLabel = UILabel()
    private let detailLabel = UILabel()
    private var updates = 0
    private var startedAt = Date()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        stateLabel.font = .systemFont(ofSize: 22, weight: .semibold)
        stateLabel.textAlignment = .center
        stateLabel.numberOfLines = 0

        detailLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        detailLabel.textColor = .secondaryLabel
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [stateLabel, detailLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = kCLDistanceFilterNone
        manager.pausesLocationUpdatesAutomatically = false
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true

        start()
    }

    private func start() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestAlwaysAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
            startedAt = Date()
            render("运行中")
        case .denied, .restricted:
            render("定位权限被拒绝")
        @unknown default:
            render("未知状态")
        }
    }

    private func render(_ state: String) {
        stateLabel.text = state

        let status: String
        switch manager.authorizationStatus {
        case .authorizedAlways: status = "always"
        case .authorizedWhenInUse: status = "when-in-use"
        case .denied: status = "denied"
        case .restricted: status = "restricted"
        case .notDetermined: status = "not-determined"
        @unknown default: status = "unknown"
        }

        let elapsed = Int(Date().timeIntervalSince(startedAt))
        detailLabel.text = """
        authorization: \(status)
        updates: \(updates)
        running: \(elapsed / 60)m \(elapsed % 60)s
        """
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        start()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        updates += 1
        if updates % 4 == 0 {
            render("运行中")
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        stateLabel.text = "定位失败：\(error.localizedDescription)"
    }
}
