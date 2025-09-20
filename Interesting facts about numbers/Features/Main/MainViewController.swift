//
//  ViewController.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 15.09.25.
//

import UIKit

class MainViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var numberTextField: UITextField!

    private var loadingView: UIView?

    private lazy var viewModel: MainViewModel = {
        return MainViewModel(service: NumbersApiManager.shared,
                             persistence: CoreDataManager.shared)
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Register nib
        tableView.register(UINib(nibName: "NumberInfoTableViewCell", bundle: nil),
                           forCellReuseIdentifier: NumberInfoTableViewCell.reuseIdentifier)

        bindViewModel()
        viewModel.loadStored()
    }

    private func bindViewModel() {
        viewModel.onLoadingChange = { [weak self] isLoading in
            DispatchQueue.main.async {
                if isLoading {
                    self?.showLoading()
                } else {
                    self?.hideLoading()
                }
            }
        }

        viewModel.onDataUpdated = { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
                self?.numberTextField.text = ""
            }
        }

        viewModel.onError = { [weak self] message in
            DispatchQueue.main.async {
                let alert = UIAlertController(title: "Error",
                                              message: message,
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(alert, animated: true)
            }
        }

        viewModel.onShowDetail = { [weak self] numberInfo in
            DispatchQueue.main.async {
                self?.performSegue(withIdentifier: "showDetailSegue", sender: numberInfo)
            }
        }
    }

    @IBAction func getNumberFactAction(_ sender: Any) {
        guard let text = numberTextField.text, let number = Int(text) else {
            let alert = UIAlertController(title: "Error",
                                          message: "Please enter a valid number",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        viewModel.fetchFact(for: number)
    }

    @IBAction func getRandomFactAction(_ sender: Any) {
        viewModel.fetchRandomFact()
    }

    private func showLoading() {
        guard loadingView == nil else { return }

        let overlay = UIView(frame: view.bounds)
        overlay.backgroundColor = UIColor.white.withAlphaComponent(0.4)
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.isUserInteractionEnabled = true
        overlay.alpha = 0.0

        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.startAnimating()

        overlay.addSubview(indicator)
        view.addSubview(overlay)

        NSLayoutConstraint.activate([
            overlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlay.topAnchor.constraint(equalTo: view.topAnchor),
            overlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            indicator.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: overlay.centerYAnchor)
        ])

        UIView.animate(withDuration: 0.18) {
            overlay.alpha = 1.0
        }

        loadingView = overlay
    }

    private func hideLoading() {
        guard let overlay = loadingView else { return }

        UIView.animate(withDuration: 0.18, animations: {
            overlay.alpha = 0.0
        }, completion: { _ in
            overlay.removeFromSuperview()
        })
        loadingView = nil
    }

    // Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showDetailSegue",
           let detailVC = segue.destination as? DetailViewController,
           let numberInfo = sender as? NumberInfo {
            detailVC.viewModel = DetailViewModel(numberInfo: numberInfo)
        }
    }
}

extension MainViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numbersInfo.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let reuseId = NumberInfoTableViewCell.reuseIdentifier
        if let cell = tableView.dequeueReusableCell(withIdentifier: reuseId) as? NumberInfoTableViewCell {
            let info = viewModel.numbersInfo[indexPath.row]
            cell.configure(with: info)
            return cell
        } else {
            let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "fallbackCell")
            let info = viewModel.numbersInfo[indexPath.row]
            switch info.kind {
            case .specific(let number):
                cell.textLabel?.text = "\(number)"
            case .random:
                break
            }
            cell.detailTextLabel?.text = info.fact
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let info = viewModel.numbersInfo[indexPath.row]

        viewModel.onShowDetail?(info)
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
