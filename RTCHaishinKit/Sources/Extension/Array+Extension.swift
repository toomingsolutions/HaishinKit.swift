import Foundation

extension Array where Element == String {
    func withCStrings<R>(_ body: ([UnsafePointer<CChar>]) -> R) -> R {
        var cStringPtrs: [UnsafePointer<CChar>] = []
        cStringPtrs.reserveCapacity(count)
        func loop(_ i: Int, _ current: [UnsafePointer<CChar>], _ body: ([UnsafePointer<CChar>]) -> R) -> R {
            if i == count {
                return body(current)
            }
            return self[i].withCString { cstr in
                var next = current
                next.append(cstr)
                return loop(i + 1, next, body)
            }
        }
        return loop(0, [], body)
    }

    /// Calls `body` with a C array of C strings that all stay valid until it returns.
    func withCStringArray<R>(_ body: (UnsafeMutablePointer<UnsafePointer<CChar>?>) -> R) -> R {
        // Owned copies: a pointer taken with `withUnsafeBufferPointer` must not outlive its closure, and an optimized
        // build frees the strings before `body` runs.
        let pointerArray = UnsafeMutablePointer<UnsafePointer<CChar>?>.allocate(capacity: count)
        pointerArray.initialize(repeating: nil, count: count)
        let cStrings = map { strdup($0) }
        for (i, cString) in cStrings.enumerated() {
            pointerArray[i] = UnsafePointer(cString)
        }
        defer {
            cStrings.forEach { free($0) }
            pointerArray.deinitialize(count: count)
            pointerArray.deallocate()
        }
        return body(pointerArray)
    }
}
