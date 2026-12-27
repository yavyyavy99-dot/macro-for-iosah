import UIKit
import SwiftUI

final class KeyboardViewController: UIInputViewController {
    private var host: UIHostingController<KeyboardRootView>?
    private var typingWork: DispatchWorkItem?
    private var loopWork: DispatchWorkItem?
    private var generation = 0
    private var isLooping = false

    override func viewDidLoad() {
        super.viewDidLoad()
        let root = KeyboardRootView(
            notesProvider: { SystemRunStore.loadNotes() },
            onInsert: { [weak self] text in self?.insertNaturally(text) },
            onStartLoop: { [weak self] text in self?.startLoop(text) },
            onStop: { [weak self] in self?.stopLoop() },
            onKey: { [weak self] key in self?.insertKeyAndCheckTriggers(key) }
        )
        let controller = UIHostingController(rootView: root)
        host = controller
        addChild(controller)
        view.addSubview(controller.view)
        controller.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            controller.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controller.view.topAnchor.constraint(equalTo: view.topAnchor),
            controller.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        controller.didMove(toParent: self)
        view.heightAnchor.constraint(equalToConstant: 280).isActive = true
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopLoop()
    }

    private func cancelTyping() {
        generation += 1
        typingWork?.cancel()
        typingWork = nil
    }

    private func insertNaturally(_ text: String, completion: (() -> Void)? = nil) {
        cancelTyping()
        let token = generation
        let chars = Array(text)
        guard !chars.isEmpty else { completion?(); return }

        func typeNext(_ index: Int) {
            guard token == generation else { return }
            if index >= chars.count {
                completion?()
                return
            }
            textDocumentProxy.insertText(String(chars[index]))
            let work = DispatchWorkItem { typeNext(index + 1) }
            typingWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.065, execute: work)
        }
        typeNext(0)
    }

    private func startLoop(_ text: String) {
        stopLoop()
        guard !text.isEmpty else { return }
        isLooping = true
        typeLoopNote(text)
    }

    private func typeLoopNote(_ text: String) {
        guard isLooping else { return }
        insertNaturally(text) { [weak self] in
            guard let self, self.isLooping else { return }
            let work = DispatchWorkItem { [weak self] in
                guard let self, self.isLooping else { return }
                self.typeLoopNote(text)
            }
            self.loopWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 7.0, execute: work)
        }
    }

    private func stopLoop() {
        isLooping = false
        loopWork?.cancel()
        loopWork = nil
        cancelTyping()
    }

    private func insertKeyAndCheckTriggers(_ key: String) {
        textDocumentProxy.insertText(key)
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        let triggers: [(String, String)] = [
            ("afk check", "is aici orf"),
            ("macro", "nu e macro pizdo"),
            ("auto", "ce auto imbicilule"),
            ("script", "ce script boule")
        ]
        for (trigger, replacement) in triggers where before.lowercased().hasSuffix(trigger) {
            for _ in trigger { textDocumentProxy.deleteBackward() }
            insertNaturally(replacement)
            break
        }
    }
}
