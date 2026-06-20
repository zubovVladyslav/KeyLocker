import ApplicationServices
import Foundation

final class KeyboardLockService: @unchecked Sendable {
    private let stateLock = NSLock()
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var tapThread: Thread?
    private var tapRunLoop: CFRunLoop?
    private var isActive = false

    func isAccessibilityGranted() -> Bool {
        AXIsProcessTrusted()
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    func lock() -> Bool {
        guard isAccessibilityGranted() else {
            requestAccessibilityPermission()
            return false
        }

        stateLock.lock()
        if isActive {
            stateLock.unlock()
            return true
        }
        stateLock.unlock()

        let semaphore = DispatchSemaphore(value: 0)
        var tapCreated = false

        let thread = Thread { [weak self] in
            guard let self else { return }
            tapCreated = self.startEventTap()
            semaphore.signal()
            if tapCreated {
                RunLoop.current.run()
            }
        }
        thread.name = "KeyLockerEventTap"
        tapThread = thread
        thread.start()

        _ = semaphore.wait(timeout: .now() + 2.0)
        return tapCreated
    }

    func unlock() {
        stateLock.lock()
        guard isActive else {
            stateLock.unlock()
            return
        }
        isActive = false
        stateLock.unlock()

        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }

        if let source = runLoopSource {
            CFRunLoopSourceInvalidate(source)
            runLoopSource = nil
        }

        if let runLoop = tapRunLoop {
            CFRunLoopStop(runLoop)
        }

        eventTap = nil
        tapThread = nil
        tapRunLoop = nil
    }

    private func startEventTap() -> Bool {
        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else {
                return Unmanaged.passRetained(event)
            }

            let service = Unmanaged<KeyboardLockService>.fromOpaque(refcon).takeUnretainedValue()

            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                service.stateLock.lock()
                let tap = service.eventTap
                service.stateLock.unlock()

                if let tap {
                    CGEvent.tapEnable(tap: tap, enable: true)
                }
                return Unmanaged.passRetained(event)
            }

            return nil
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return false
        }

        stateLock.lock()
        eventTap = tap
        isActive = true
        stateLock.unlock()

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        tapRunLoop = CFRunLoopGetCurrent()
        CFRunLoopAddSource(tapRunLoop, runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        return true
    }

    deinit {
        unlock()
    }
}
