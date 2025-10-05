import UIKit

class LoadingOverlay {

    static let shared = LoadingOverlay()

    private var overlayView: UIView?
    private var loaderImageView: UIImageView?

    private init() {}

    func show() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return
        }

        hide()

        let overlay = UIView(frame: window.bounds)
        overlay.backgroundColor = .appBackground
        overlay.alpha = 0

        let imageView = UIImageView(image: UIImage(named: "loader"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit

        overlay.addSubview(imageView)
        window.addSubview(overlay)

        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80)
        ])

        self.overlayView = overlay
        self.loaderImageView = imageView

        UIView.animate(withDuration: 0.2) {
            overlay.alpha = 1
        }

        startRotation(imageView: imageView)
    }

    func hide(completion: (() -> Void)? = nil) {
        guard let overlay = overlayView else {
            completion?()
            return
        }

        UIView.animate(withDuration: 0.3, animations: {
            overlay.alpha = 0
        }, completion: { _ in
            self.loaderImageView?.layer.removeAllAnimations()
            overlay.removeFromSuperview()
            self.overlayView = nil
            self.loaderImageView = nil
            completion?()
        })
    }

    private func startRotation(imageView: UIImageView) {
        let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.toValue = NSNumber(value: Double.pi * 2)
        rotation.duration = 1.0
        rotation.isCumulative = true
        rotation.repeatCount = Float.infinity
        imageView.layer.add(rotation, forKey: "rotationAnimation")
    }
}
