import UIKit

class FavoritesTransitionDelegate: NSObject, UIViewControllerTransitioningDelegate {

    func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        return FavoritesFlipAnimator(isPresenting: true)
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return FavoritesFlipAnimator(isPresenting: false)
    }
}

class FavoritesFlipAnimator: NSObject, UIViewControllerAnimatedTransitioning {

    let isPresenting: Bool
    let duration: TimeInterval = 0.8

    init(isPresenting: Bool) {
        self.isPresenting = isPresenting
        super.init()
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return duration
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        if isPresenting {
            animatePresentation(using: transitionContext)
        } else {
            animateDismissal(using: transitionContext)
        }
    }

    private func animatePresentation(using transitionContext: UIViewControllerContextTransitioning) {
        guard let toView = transitionContext.view(forKey: .to),
              let fromView = transitionContext.view(forKey: .from) else {
            transitionContext.completeTransition(false)
            return
        }

        let containerView = transitionContext.containerView
        let finalFrame = transitionContext.finalFrame(for: transitionContext.viewController(forKey: .to)!)

        containerView.addSubview(toView)
        toView.frame = finalFrame

        var perspective = CATransform3DIdentity
        perspective.m34 = -1.0 / 1000.0
        containerView.layer.sublayerTransform = perspective

        toView.layer.transform = CATransform3DMakeRotation(.pi / 2, 0, 1, 0)
        toView.alpha = 0

        UIView.animateKeyframes(withDuration: duration, delay: 0, options: [], animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                fromView.layer.transform = CATransform3DMakeRotation(-.pi / 2, 0, 1, 0)
                fromView.alpha = 0.5
            }

            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                toView.layer.transform = CATransform3DIdentity
                toView.alpha = 1
            }
        }, completion: { _ in
            fromView.layer.transform = CATransform3DIdentity
            fromView.alpha = 1
            containerView.layer.sublayerTransform = CATransform3DIdentity
            transitionContext.completeTransition(true)
        })
    }

    private func animateDismissal(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromView = transitionContext.view(forKey: .from),
              let toView = transitionContext.view(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }

        let containerView = transitionContext.containerView
        containerView.insertSubview(toView, belowSubview: fromView)

        var perspective = CATransform3DIdentity
        perspective.m34 = -1.0 / 1000.0
        containerView.layer.sublayerTransform = perspective

        toView.layer.transform = CATransform3DMakeRotation(-.pi / 2, 0, 1, 0)
        toView.alpha = 0.5

        UIView.animateKeyframes(withDuration: duration, delay: 0, options: [], animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                fromView.layer.transform = CATransform3DMakeRotation(.pi / 2, 0, 1, 0)
                fromView.alpha = 0
            }

            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                toView.layer.transform = CATransform3DIdentity
                toView.alpha = 1
            }
        }, completion: { _ in
            fromView.removeFromSuperview()
            containerView.layer.sublayerTransform = CATransform3DIdentity
            transitionContext.completeTransition(true)
        })
    }
}

