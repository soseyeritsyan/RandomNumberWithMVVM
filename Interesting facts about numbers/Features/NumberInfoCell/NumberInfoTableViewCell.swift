//
//  NumberInfoTableViewCell.swift
//  Interesting facts about numbers
//
//  Created by sose yeritsyan on 16.09.25.
//

import UIKit

class NumberInfoTableViewCell: UITableViewCell {
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var factLabel: UILabel!
    
    static let reuseIdentifier = "NumberFactCell"
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func configure(with info: NumberInfo) {
        switch info.kind {
            case .specific(let value):
            numberLabel.text = "\(value)"
            case .random:
                // Do nothing
                break
            }
        factLabel.text = info.fact
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}
