//
// Copyright Amazon.com Inc. or its affiliates.
// All Rights Reserved.
//
// SPDX-License-Identifier: Apache-2.0
//

import XCTest
import AVFoundation
@testable import FaceLiveness

final class LivenessCaptureSessionTests: XCTestCase {
    private final class SpyCaptureSession: AVCaptureSession {
        var stoppedOnMainThread: Bool?

        override var isRunning: Bool { true }

        override func stopRunning() {
            stoppedOnMainThread = Thread.isMainThread
        }
    }

    private final class NoopSampleBufferDelegate: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {}

    private func makeSession() -> LivenessCaptureSession {
        LivenessCaptureSession(
            captureDevice: LivenessCaptureDevice(avCaptureDevice: nil),
            outputDelegate: NoopSampleBufferDelegate()
        )
    }

    /// Given: A running capture session
    /// When: `stopRunning()` is called from the main thread
    /// Then: The blocking `AVCaptureSession.stopRunning()` runs off the main thread,
    ///       and the session is released straight away
    func testStopRunningDoesNotBlockMainThread() {
        let session = makeSession()
        let spy = SpyCaptureSession()
        session.captureSession = spy

        XCTAssertTrue(Thread.isMainThread)
        session.stopRunning()
        XCTAssertNil(session.captureSession)

        session.waitForConfigurationQueue()
        XCTAssertEqual(spy.stoppedOnMainThread, false)
    }

    /// Given: A capture session that was already stopped
    /// When: `stopRunning()` is called again
    /// Then: Nothing happens
    func testStopRunningTwiceIsANoop() {
        let session = makeSession()
        let spy = SpyCaptureSession()
        session.captureSession = spy

        session.stopRunning()
        session.waitForConfigurationQueue()
        spy.stoppedOnMainThread = nil

        session.stopRunning()
        session.waitForConfigurationQueue()
        XCTAssertNil(spy.stoppedOnMainThread)
    }
}
