//
//  PhotoDetailViewController.swift
//  PhotoPortfolioApp
//

import UIKit

class PhotoDetailViewController: UIViewController {
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var closeButton: UIButton!
    
    private var photos: [Photo] = []
    private var currentIndex: Int = 0
    private var pageViewController: UIPageViewController!

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        setupPageViewController()
        setupPageControl()
        showInitialPage()
        setupSwipeGesture()
    }
    
    @IBAction func closeButtonTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    func configure(photos: [Photo], selectedIndex: Int) {
        self.photos = photos
        self.currentIndex = selectedIndex
    }

    private func showInitialPage() {
        guard let initialViewController = viewController(at: currentIndex) else {
            return
        }
        pageViewController.setViewControllers(
            [initialViewController],
            direction: .forward,
            animated: false
        )
    }

    private func setupPageViewController() {
        pageViewController = UIPageViewController(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal,
            options: nil
        )

        pageViewController.dataSource = self
        pageViewController.delegate = self

        addChild(pageViewController)

        view.addSubview(pageViewController.view)

        pageViewController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            pageViewController.view.topAnchor.constraint(
                equalTo: view.topAnchor
            ),
            pageViewController.view.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            pageViewController.view.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            pageViewController.view.bottomAnchor.constraint(
                equalTo: pageControl.topAnchor
            )
        ])
        pageViewController.didMove(toParent: self)
        view.bringSubviewToFront(closeButton)
    }

    private func setupPageControl() {
        pageControl.numberOfPages = photos.count
        pageControl.currentPage = currentIndex
    }

    private func viewController(at index: Int) -> PhotoPageContentViewController? {
        guard photos.indices.contains(index) else {
            return nil
        }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let controller = storyboard.instantiateViewController(
            withIdentifier: "PhotoPageContentViewController"
        ) as? PhotoPageContentViewController else {
            return nil
        }
        controller.photo = photos[index]
        return controller
    }
    
    private func setupSwipeGesture() {
        let swipeGesture = UISwipeGestureRecognizer(
            target: self,
            action: #selector(handleSwipeDown)
        )
        swipeGesture.direction = .down
        view.addGestureRecognizer(swipeGesture)
    }
    
    @objc
    private func handleSwipeDown() {
        dismiss(animated: true)
    }
}

// MARK: - UIPageViewControllerDataSource
extension PhotoDetailViewController: UIPageViewControllerDataSource {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        guard let controller = viewController
            as? PhotoPageContentViewController,
              let index = photos.firstIndex(where: {
                  $0.id == controller.photo?.id
              }) else {
            return nil
        }
        return self.viewController(at: index - 1)
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        guard let controller = viewController
            as? PhotoPageContentViewController,
              let index = photos.firstIndex(where: {
                  $0.id == controller.photo?.id
              }) else {
            return nil
        }
        return self.viewController(at: index + 1)
    }
}

// MARK: - UIPageViewControllerDelegate
extension PhotoDetailViewController: UIPageViewControllerDelegate {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard completed,
              let controller = pageViewController.viewControllers?.first
                as? PhotoPageContentViewController,
              let index = photos.firstIndex(where: {
                  $0.id == controller.photo?.id
              }) else {
            return
        }
        currentIndex = index
        pageControl.currentPage = index
    }
}
