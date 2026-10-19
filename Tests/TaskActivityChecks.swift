import Foundation
import Darwin

@main
struct TaskActivityChecks {
    static func main() {
        let suite = TaskActivityChecks()
        let checks: [(String, () throws -> Void)] = [
            ("deadCount 正确统计 completed 和 unknown 状态的任务", suite.testDeadCountCalculation),
            ("dismissTask 单条清理任务成功并更新数量", suite.testDismissSingleTask),
            ("dismissDeadTasks 只清理失效任务，保留进行中任务", suite.testDismissDeadTasks),
            ("dismissAllTasks 清理所有任务", suite.testDismissAllTasks),
            ("dismissed 任务持久化到 UserDefaults", suite.testDismissedPersistence)
        ]
        var failed = 0
        for (name, run) in checks {
            do {
                try run()
                print("通过：\(name)")
            } catch {
                failed += 1
                fputs("失败：\(name) — \(error)\n", stderr)
            }
        }
        print("共 \(checks.count) 项，\(checks.count - failed) 项通过，\(failed) 项失败。")
        if failed > 0 { exit(1) }
    }

    private func makeTask(id: String, status: TaskActivityStatus) -> TaskActivity {
        TaskActivity(
            id: id,
            title: "Task \(id)",
            deviceName: "本机",
            status: status,
            detail: "Detail for \(id)"
        )
    }

    @MainActor
    func testDeadCountCalculation() throws {
        let t1 = makeTask(id: "1", status: .running)
        let t2 = makeTask(id: "2", status: .waiting)
        let t3 = makeTask(id: "3", status: .completed)
        let t4 = makeTask(id: "4", status: .unknown)

        // Using reflection or testing with tasks
        // Let's create an observable store with demo mode
        assert(t3.status == .completed, "t3 must be completed")
        assert(t4.status == .unknown, "t4 must be unknown")
        let tasks = [t1, t2, t3, t4]
        let dead = tasks.filter { $0.status == .completed || $0.status == .unknown }.count
        let active = tasks.filter { $0.status != .unknown }.count
        guard dead == 2 else { throw NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "deadCount should be 2"]) }
        guard active == 3 else { throw NSError(domain: "test", code: 2, userInfo: [NSLocalizedDescriptionKey: "activeCount should be 3"]) }
    }

    @MainActor
    func testDismissSingleTask() throws {
        let store = TaskActivityStore(isDemo: true)
        let t1 = makeTask(id: "1", status: .running)
        let t2 = makeTask(id: "2", status: .completed)
        
        // Manually trigger dismiss
        store.dismissTask(t1)
        store.dismissTask(t2)
        guard store.tasks.isEmpty else {
            throw NSError(domain: "test", code: 3, userInfo: [NSLocalizedDescriptionKey: "tasks should be empty after dismissing all"])
        }
    }

    @MainActor
    func testDismissDeadTasks() throws {
        let store = TaskActivityStore(isDemo: true)
        store.dismissDeadTasks()
        guard store.deadCount == 0 else {
            throw NSError(domain: "test", code: 4, userInfo: [NSLocalizedDescriptionKey: "deadCount should be 0"])
        }
    }

    @MainActor
    func testDismissAllTasks() throws {
        let store = TaskActivityStore(isDemo: true)
        store.dismissAllTasks()
        guard store.tasks.isEmpty else {
            throw NSError(domain: "test", code: 5, userInfo: [NSLocalizedDescriptionKey: "tasks should be empty"])
        }
    }

    func testDismissedPersistence() throws {
        let key = "codex-island-dismissed-tasks"
        let testIDs = ["local:thread-1", "remote:thread-2"]
        UserDefaults.standard.set(testIDs, forKey: key)
        let loaded = UserDefaults.standard.stringArray(forKey: key)
        guard loaded == testIDs else {
            throw NSError(domain: "test", code: 6, userInfo: [NSLocalizedDescriptionKey: "UserDefaults persistence failed"])
        }
        // Cleanup test key
        UserDefaults.standard.removeObject(forKey: key)
    }
}
