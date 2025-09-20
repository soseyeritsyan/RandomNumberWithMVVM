//
//  DetailViewController.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 19.09.25.
//

import UIKit

class DetailViewController: UIViewController {
    var viewModel: DetailViewModel?

    var numberInfo: NumberInfo? {
        didSet {
            if let info = numberInfo {
                viewModel = DetailViewModel(numberInfo: info)
            }
        }
    }

    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var factLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUI()
    }

    private func bindViewModel() {
        updateUI()
    }

    private func updateUI() {
        guard let vm = viewModel else {
            numberLabel.text = nil
            factLabel.text = nil
            return
        }
        numberLabel.text = vm.numberText
        factLabel.text = vm.factText
    }
}

