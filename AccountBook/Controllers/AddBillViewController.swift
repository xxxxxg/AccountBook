//
//  AddBillViewController.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 新增记账：支出/收入切换、分类、金额、日期、备注、保存
final class AddBillViewController: UIViewController {

    private lazy var scrollView: UIScrollView = {
        let v = UIScrollView()
        v.alwaysBounceVertical = true
        v.keyboardDismissMode = .interactive
        return v
    }()

    private lazy var contentView: UIView = {
        let v = UIView()
        return v
    }()

    private lazy var typeSegment: UISegmentedControl = {
        let s = UISegmentedControl(items: ["支出", "收入"])
        s.selectedSegmentIndex = 0
        s.addTarget(self, action: #selector(onTypeChanged), for: .valueChanged)
        return s
    }()

    private lazy var categoryTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "分类"
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var flowLayout: UICollectionViewFlowLayout = {
        let f = UICollectionViewFlowLayout()
        f.minimumInteritemSpacing = 10
        f.minimumLineSpacing = 10
        f.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        return f
    }()

    private lazy var categoryCollectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: flowLayout)
        cv.backgroundColor = .clear
        cv.isScrollEnabled = false
        cv.register(AddBillCategoryCollectionCell.self, forCellWithReuseIdentifier: AddBillCategoryCollectionCell.reuseId)
        cv.dataSource = self
        cv.delegate = self
        return cv
    }()

    private lazy var amountTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "金额"
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var amountField: UITextField = {
        let t = UITextField()
        t.placeholder = "请输入金额（支持小数）"
        t.keyboardType = .decimalPad
        t.borderStyle = .roundedRect
        t.font = .systemFont(ofSize: 16, weight: .regular)
        t.delegate = self
        return t
    }()

    private lazy var dateTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "日期"
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var datePicker: UIDatePicker = {
        let p = UIDatePicker()
        p.datePickerMode = .date
        p.preferredDatePickerStyle = .wheels
        p.locale = Locale(identifier: "zh_CN")
        p.maximumDate = Date()
        return p
    }()

    private lazy var remarkTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "备注（可选）"
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var remarkField: UITextField = {
        let t = UITextField()
        t.placeholder = "填写备注"
        t.borderStyle = .roundedRect
        t.font = .systemFont(ofSize: 16, weight: .regular)
        return t
    }()

    private lazy var saveButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("保存", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        b.backgroundColor = .systemBlue
        b.setTitleColor(.white, for: .normal)
        b.layer.cornerRadius = 10
        b.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        return b
    }()

    private var categoryNames: [String] = []
    private var selectedCategoryIndex: Int = 0
    private var installedCategoryCollectionHeight: CGFloat = -1

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "新增记账"
        setupUI()
        setupConstraints()
        setupBindData()
        reloadCategories()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutCategoryCollection()
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(typeSegment)
        contentView.addSubview(categoryTitleLabel)
        contentView.addSubview(categoryCollectionView)
        contentView.addSubview(amountTitleLabel)
        contentView.addSubview(amountField)
        contentView.addSubview(dateTitleLabel)
        contentView.addSubview(datePicker)
        contentView.addSubview(remarkTitleLabel)
        contentView.addSubview(remarkField)
        contentView.addSubview(saveButton)
    }

    private func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView.snp.width)
        }

        typeSegment.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(32)
        }

        categoryTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(typeSegment.snp.bottom).offset(18)
            make.left.equalToSuperview().offset(16)
        }

        layoutCategoryCollection()

        amountTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(categoryCollectionView.snp.bottom).offset(18)
            make.left.equalToSuperview().offset(16)
        }

        amountField.snp.makeConstraints { make in
            make.top.equalTo(amountTitleLabel.snp.bottom).offset(8)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(44)
        }

        dateTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(amountField.snp.bottom).offset(18)
            make.left.equalToSuperview().offset(16)
        }

        datePicker.snp.makeConstraints { make in
            make.top.equalTo(dateTitleLabel.snp.bottom).offset(6)
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
        }

        remarkTitleLabel.snp.makeConstraints { make in
            make.top.equalTo(datePicker.snp.bottom).offset(12)
            make.left.equalToSuperview().offset(16)
        }

        remarkField.snp.makeConstraints { make in
            make.top.equalTo(remarkTitleLabel.snp.bottom).offset(8)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(44)
        }

        saveButton.snp.makeConstraints { make in
            make.top.equalTo(remarkField.snp.bottom).offset(24)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(48)
            make.bottom.equalToSuperview().offset(-24)
        }
    }

    /// 绑定交互默认值
    private func setupBindData() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "取消", style: .plain, target: self, action: #selector(onCancel))
    }

    @objc private func onCancel() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func onTypeChanged() {
        selectedCategoryIndex = 0
        reloadCategories()
    }

    /// 写入账单用的日期：今天用当前时刻（`.date` 选择器内部常为 00:00）；其它天用当天 0 点，与列表按自然日分组一致
    private func resolvedBillDateForSave() -> Date {
        let cal = Calendar.current
        let picked = datePicker.date
        if cal.isDateInToday(picked) {
            return Date()
        }
        return cal.startOfDay(for: picked)
    }

    private func reloadCategories() {
        let type: BillType = typeSegment.selectedSegmentIndex == 0 ? .expense : .income
        categoryNames = BillRepository.shared.fetchCategories(type: type).compactMap { $0.categoryName }
        if selectedCategoryIndex >= categoryNames.count {
            selectedCategoryIndex = max(0, categoryNames.count - 1)
        }
        installedCategoryCollectionHeight = -1
        categoryCollectionView.reloadData()
        layoutCategoryCollection()
    }

    /// 根据分类数量计算宫格高度，并刷新 SnapKit 约束
    private func layoutCategoryCollection() {
        let count = max(categoryNames.count, 1)
        let cols: CGFloat = 4
        let rows = Int(ceil(CGFloat(count) / cols))
        let lineSpacing: CGFloat = 10
        let itemHeight: CGFloat = 48
        let height = CGFloat(rows) * itemHeight + CGFloat(max(rows - 1, 0)) * lineSpacing
        if abs(height - installedCategoryCollectionHeight) < 0.5 {
            return
        }
        installedCategoryCollectionHeight = height
        categoryCollectionView.snp.remakeConstraints { make in
            make.top.equalTo(categoryTitleLabel.snp.bottom).offset(10)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(height)
        }
    }

    @objc private func onSave() {
        let raw = (amountField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Double(raw), value > 0 else {
            presentSimpleAlert(title: "提示", message: "请输入有效金额")
            return
        }
        guard !categoryNames.isEmpty else {
            presentSimpleAlert(title: "提示", message: "没有可用分类")
            return
        }
        let type: BillType = typeSegment.selectedSegmentIndex == 0 ? .expense : .income
        let name = categoryNames[selectedCategoryIndex]
        let remark = remarkField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        BillRepository.shared.createBill(
            type: type,
            categoryName: name,
            amount: value,
            date: resolvedBillDateForSave(),
            remark: remark?.isEmpty == true ? nil : remark
        )
        navigationController?.popViewController(animated: true)
    }

    private func presentSimpleAlert(title: String, message: String) {
        let ac = UIAlertController(title: title, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "好的", style: .default))
        present(ac, animated: true)
    }
}

extension AddBillViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        categoryNames.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: AddBillCategoryCollectionCell.reuseId, for: indexPath) as? AddBillCategoryCollectionCell else {
            return UICollectionViewCell()
        }
        let name = categoryNames[indexPath.item]
        cell.configure(name: name, selected: indexPath.item == selectedCategoryIndex)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedCategoryIndex = indexPath.item
        collectionView.reloadData()
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cols: CGFloat = 4
        let spacing: CGFloat = 10
        let w = (collectionView.bounds.width - (cols - 1) * spacing) / cols
        return CGSize(width: floor(w * 100) / 100, height: 48)
    }
}

extension AddBillViewController: UITextFieldDelegate {

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard textField === amountField else { return true }
        let allowed = CharacterSet(charactersIn: "0123456789.")
        if string.rangeOfCharacter(from: allowed.inverted) != nil {
            return false
        }
        let current = textField.text ?? ""
        guard let r = Range(range, in: current) else { return true }
        let next = current.replacingCharacters(in: r, with: string)
        if next.components(separatedBy: ".").count > 2 {
            return false
        }
        return true
    }
}
