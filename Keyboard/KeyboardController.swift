import UIKit
import AVFoundation

class KeyboardController: UIInputViewController {
    private var recorder: AVAudioRecorder?
    private let status = UILabel()
    private var recording = false
    override func viewDidLoad() {
        super.viewDidLoad()
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -8)
        ])
        status.text = "点击麦克风测试录音权限"
        status.textAlignment = .center
        status.numberOfLines = 0
        stack.addArrangedSubview(status)
        for (title, action) in [("🎙 测试录音", #selector(toggleRecording)), ("插入测试文字", #selector(insertText)), ("🌐 切换键盘", #selector(nextKeyboard))] {
            let button = UIButton(type: .system)
            button.setTitle(title, for: .normal)
            button.addTarget(self, action: action, for: .touchUpInside)
            stack.addArrangedSubview(button)
        }
    }
    @objc private func toggleRecording() {
        if recording {
            recorder?.stop()
            recorder = nil
            recording = false
            status.text = "录音已停止"
            return
        }
        let session = AVAudioSession.sharedInstance()
        guard session.recordPermission == .granted else {
            status.text = "键盘没有麦克风权限（\(session.recordPermission.rawValue)）"
            return
        }
        do {
            try session.setCategory(.playAndRecord, mode: .measurement)
            try session.setActive(true)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("test.m4a")
            recorder = try AVAudioRecorder(url: url, settings: [AVFormatIDKey: Int(kAudioFormatMPEG4AAC), AVSampleRateKey: 16000, AVNumberOfChannelsKey: 1])
            recording = recorder?.record() == true
            status.text = recording ? "录音成功，点击停止" : "录音启动失败"
        } catch {
            status.text = "录音失败：\(error.localizedDescription)"
        }
    }
    @objc private func insertText() { textDocumentProxy.insertText("TinyASR 输入测试") }
    @objc private func nextKeyboard() { advanceToNextInputMode() }
}
