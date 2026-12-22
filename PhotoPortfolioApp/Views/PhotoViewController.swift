//
//  ViewController.swift
//  PhotoPortfolioApp
//

import UIKit
import RxSwift
import RxCocoa

class PhotoViewController: UIViewController {
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var viewModel: PhotoSearchViewModel?
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let statusLabel = UILabel()
    private let bag = DisposeBag()
    private var photos: [Photo] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // TODO: ClientID、ClientSecret
        let api = PhotoRequest(clientID: "", clientSecret: "")
        self.viewModel = PhotoSearchViewModel(api: api)
        
        setView()
        setupCollectionView()
        bindViewModel()
    }

    private func setView() {
        searchBar.placeholder = "キーワードを入力して検索してください"
        searchBar.delegate = self
        
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.textColor = .secondaryLabel
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.isHidden = true
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(activityIndicator)
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            activityIndicator.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            ),

            statusLabel.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            statusLabel.centerYAnchor.constraint(
                 equalTo: view.centerYAnchor
            ),
            statusLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: view.leadingAnchor,
                constant: 24
            ),
            statusLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: view.trailingAnchor,
                constant: -24
            )
        ])
        
        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        collectionView.collectionViewLayout = layout
        collectionView.register(
            UINib(nibName: "PhotoCell", bundle: nil),
            forCellWithReuseIdentifier: PhotoCell.reuseID
        )
        collectionView.dataSource = self
        collectionView.delegate = self
    }

    private func bindViewModel() {
        guard let viewModel else { return }

        searchBar.rx.text.orEmpty
            .bind(to: viewModel.query)
            .disposed(by: bag)

        viewModel.photos
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] items in
                guard let self else { return }

                self.photos = items
                self.collectionView.reloadData()
            })
            .disposed(by: bag)

        viewModel.state
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] state in
                guard let self else { return }

                switch state {
                case .idle:
                    self.activityIndicator.stopAnimating()
                    self.statusLabel.isHidden = true
                    self.collectionView.isHidden = true

                case .loading:
                    self.collectionView.isHidden = true
                    self.statusLabel.isHidden = true
                    self.activityIndicator.startAnimating()

                case .success:
                    self.activityIndicator.stopAnimating()
                    self.statusLabel.isHidden = true
                    self.collectionView.isHidden = false

                case .empty:
                    self.activityIndicator.stopAnimating()
                    self.collectionView.isHidden = true
                    self.statusLabel.text = "該当する画像が見つかりませんでした"
                    self.statusLabel.isHidden = false

                case .failure(let message):
                    print("error: \(message)")
                    self.activityIndicator.stopAnimating()
                    self.collectionView.isHidden = true
                    self.statusLabel.text = "画像を読み込めませんでした"
                    self.statusLabel.isHidden = false
                }
            })
            .disposed(by: bag)
    }
    
    @objc
    private func dismissKeyboard() {
        guard photos.isEmpty else {
            return
        }
        view.endEditing(true)
    }
}

// MARK: - UISearchBarDelegate
extension PhotoViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        viewModel?.search(searchBar.text ?? "")
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            viewModel?.search("")
        }
    }
}

// MARK: - UICollectionView
extension PhotoViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        photos.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PhotoCell.reuseID,
            for: indexPath
        ) as? PhotoCell else {
            return UICollectionViewCell()
        }
        cell.set(with: photos[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension PhotoViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let detailViewController = storyboard.instantiateViewController(withIdentifier: "PhotoDetailViewController") as? PhotoDetailViewController else {
            return
        }
        detailViewController.configure(photos: photos, selectedIndex: indexPath.item)
        detailViewController.modalPresentationStyle = .fullScreen
        present(detailViewController, animated: true)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension PhotoViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let columns: CGFloat = 4
          let spacing: CGFloat = 8
          let inset: CGFloat = 8

          let totalSpacing = spacing * (columns - 1) + inset * 2
          let itemWidth = (collectionView.bounds.width - totalSpacing) / columns

          return CGSize(
              width: floor(itemWidth),
              height: floor(itemWidth) + 24
          )
    }
}
