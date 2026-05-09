import IOKit.pwr_mgt
import Foundation

class SleepAssertion {
    static let shared = SleepAssertion()
    private var assertionID: IOPMAssertionID = 0
    private var isHeld = false

    private init() {}

    func create() {
        guard !isHeld else { return }

        let name = "LidLock - Active CLI process detected" as CFString
        let type = kIOPMAssertionTypePreventSystemSleep as CFString

        let result = IOPMAssertionCreateWithName(
            type,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            name,
            &assertionID
        )

        if result == kIOReturnSuccess {
            isHeld = true
        }
    }

    func release() {
        guard isHeld else { return }
        IOPMAssertionRelease(assertionID)
        assertionID = 0
        isHeld = false
    }

    deinit {
        release()
    }
}
