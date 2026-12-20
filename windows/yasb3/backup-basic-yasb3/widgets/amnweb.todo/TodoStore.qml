pragma Singleton

// Tasks shared by every Todo widget on every bar, saved as JSON with FileStore.
import QtQuick
import Yasb
import Yasb.Common

QtObject {
    id: store

    readonly property DataFolder dataFolder: DataFolder {}
    readonly property string defaultPath: dataFolder.file("todo.json")
    readonly property int saveDelay: 500
    readonly property var groups: ["overdue", "today", "upcoming", "none"]

    // Rows: uid, text, due ("yyyy-MM-dd" or ""), priority (0 none, 1 low, 2 high), created, reminded ("yyyy-MM-dd"
    // or "") and group. Open tasks are in group order, newest first in each group; done ones in the order they were
    // completed
    readonly property ListModel openTasks: ListModel {}
    readonly property ListModel doneTasks: ListModel {}
    readonly property int openCount: openTasks.count
    readonly property int doneCount: doneTasks.count
    readonly property int count: openTasks.count + doneTasks.count
    readonly property int overdueCount: _counts.overdue
    readonly property int todayCount: _counts.today
    readonly property int upcomingCount: _counts.upcoming
    readonly property int noDateCount: _counts.none
    readonly property string today: _today
    readonly property string tomorrow: _dayAfter(_today, 1)
    readonly property string yesterday: _dayAfter(_today, -1)
    readonly property string filePath: _filePath
    readonly property string error: _error
    // Set by the widget: a toast once a day for tasks due today or tomorrow
    property bool reminders: true

    property var _counts: ({ overdue: 0, today: 0, upcoming: 0, none: 0 })
    property string _today: dateKey(new Date())
    property string _filePath: ""
    property string _path: ""
    property string _error: ""
    property bool _readFailed: false

    readonly property Timer _saveTimer: Timer {
        interval: store.saveDelay
        onTriggered: store.save()
    }

    readonly property Timer _clock: Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: store._tick()
    }

    readonly property Connections _quit: Connections {
        target: Qt.application
        function onAboutToQuit() {
            if (store._saveTimer.running)
                store.save()
        }
    }

    function dateKey(date: date): string {
        return Qt.formatDate(date, "yyyy-MM-dd")
    }

    function toDate(key: string): date {
        const [y, m, d] = key.split("-").map(Number)
        return new Date(y, m - 1, d)
    }

    // "overdue", "today", "upcoming" or "none"
    function groupOf(due: string): string {
        if (due === "")
            return "none"
        return due < _today ? "overdue" : due === _today ? "today" : "upcoming"
    }

    // Uses the file at path, "" for the default
    function use(path: string) {
        const target = path.trim() === "" ? defaultPath : path.trim()
        const full = FileStore.resolve(target)
        if (full === _filePath)
            return
        if (_filePath !== "" && _saveTimer.running)
            save()
        _path = target
        _filePath = full
        _error = ""
        _readFailed = false
        const raw = FileStore.read(target)
        if (raw.trim() !== "")
            _load(raw)
        else if (count > 0)
            save()
        _tick()
    }

    // The task as a plain object, with done, or null
    function task(uid: string): var {
        const [model, i] = _find(uid)
        if (i < 0)
            return null
        const t = model.get(i)
        return { uid: t.uid, text: t.text, due: t.due, priority: t.priority, created: t.created, reminded: t.reminded,
            group: t.group, done: model === doneTasks }
    }

    function add(text: string): string {
        const uid = Date.now().toString(36) + Math.random().toString(36).slice(2, 8)
        // No reminder for a date set today
        _insertOpen({ uid: uid, text: text, due: "", priority: 0, created: Date.now(), reminded: _today }, false)
        _changed()
        return uid
    }

    function setText(uid: string, text: string) {
        _set(uid, "text", text)
    }

    function setPriority(uid: string, priority: int) {
        _set(uid, "priority", priority)
    }

    function setDue(uid: string, due: string) {
        const t = task(uid)
        if (t === null || t.due === due)
            return
        t.due = due
        t.reminded = _today
        const [model, i] = _find(uid)
        model.setProperty(i, "due", due)
        model.setProperty(i, "reminded", _today)
        if (!t.done) {
            openTasks.setProperty(i, "group", groupOf(due))
            // Moved, not removed and added, so the row stays the same item
            openTasks.move(i, _openIndex(openTasks.get(i), false, i), 1)
        }
        _changed()
    }

    // Done tasks go to the end of the completed ones; reopened ones to the top of their group
    function setDone(uid: string, done: bool) {
        const t = task(uid)
        if (t === null || t.done === done)
            return
        if (done) {
            openTasks.remove(_find(uid)[1])
            t.group = "done"
            delete t.done
            doneTasks.append(t)
        } else {
            doneTasks.remove(_find(uid)[1])
            _insertOpen(t, true)
        }
        _changed()
    }

    function remove(uid: string) {
        const [model, i] = _find(uid)
        if (i < 0)
            return
        model.remove(i)
        _changed()
    }

    function clearDone() {
        doneTasks.clear()
        _changed()
    }

    function save() {
        _saveTimer.stop()
        if (_filePath === "" || _readFailed)
            return
        const list = []
        for (const [model, done] of [[openTasks, false], [doneTasks, true]]) {
            for (let i = 0; i < model.count; i++) {
                const t = model.get(i)
                list.push({ uid: t.uid, text: t.text, done: done, due: t.due, priority: t.priority, created: t.created,
                    reminded: t.reminded })
            }
        }
        if (FileStore.write(_path, JSON.stringify({ version: 1, tasks: list }, null, 2)))
            _error = ""
        else
            _error = qsTr("%1 could not be written. YASB's log says why.").arg(_filePath)
    }

    // Returns [model, index], index -1 when no task has uid
    function _find(uid: string): list<var> {
        for (const model of [openTasks, doneTasks]) {
            for (let i = 0; i < model.count; i++) {
                if (model.get(i).uid === uid)
                    return [model, i]
            }
        }
        return [openTasks, -1]
    }

    function _set(uid: string, role: string, value: var) {
        const [model, i] = _find(uid)
        if (i < 0 || model.get(i)[role] === value)
            return
        model.setProperty(i, role, value)
        _changed()
    }

    // Where an open task goes among the others, skipping the row at self: first in its group when top is true, else
    // by creation, newest first. The index is the one it gets once it's there
    function _openIndex(row: var, top: bool, self: int): int {
        const rank = groups.indexOf(row.group)
        let place = 0
        for (let i = 0; i < openTasks.count; i++) {
            if (i === self)
                continue
            const other = openTasks.get(i)
            const otherRank = groups.indexOf(other.group)
            if (otherRank > rank || (otherRank === rank && (top || other.created < row.created)))
                break
            place++
        }
        return place
    }

    function _insertOpen(t: var, top: bool) {
        const row = { uid: t.uid, text: t.text, due: t.due, priority: t.priority, created: t.created,
            reminded: t.reminded, group: groupOf(t.due) }
        openTasks.insert(_openIndex(row, top, -1), row)
    }

    // A file that can't be read is never written over
    function _load(raw: string) {
        let list
        try {
            list = JSON.parse(raw).tasks
            if (!Array.isArray(list))
                throw new Error(qsTr("it holds no list of tasks"))
        } catch (e) {
            _error = qsTr("%1 could not be read: %2").arg(_filePath).arg(e.message)
            _readFailed = true
            console.warn("Todo:", _error)
            return
        }
        openTasks.clear()
        doneTasks.clear()
        for (const t of list) {
            if (t.done)
                doneTasks.append({ uid: t.uid, text: t.text, due: t.due, priority: t.priority, created: t.created,
                    reminded: t.reminded, group: "done" })
            else
                _insertOpen(t, false)
        }
        _recount()
    }

    function _changed() {
        _recount()
        if (!_readFailed)
            _saveTimer.restart()
    }

    function _recount() {
        const counts = { overdue: 0, today: 0, upcoming: 0, none: 0 }
        for (let i = 0; i < openTasks.count; i++)
            counts[openTasks.get(i).group]++
        _counts = counts
    }

    function _dayAfter(key: string, days: int): string {
        const d = toDate(key)
        d.setDate(d.getDate() + days)
        return dateKey(d)
    }

    // Each task again in its group, after the day changed
    function _regroup() {
        const rows = []
        for (let i = 0; i < openTasks.count; i++)
            rows.push(openTasks.get(i))
        const copies = rows.map(t => ({ uid: t.uid, text: t.text, due: t.due, priority: t.priority, created: t.created,
            reminded: t.reminded }))
        openTasks.clear()
        for (const t of copies)
            _insertOpen(t, false)
        _recount()
    }

    // A new day, and one toast for tasks due today or tomorrow that weren't reminded today
    function _tick() {
        const now = dateKey(new Date())
        if (now !== _today) {
            _today = now
            _regroup()
        }
        if (!reminders || _filePath === "" || _readFailed)
            return
        const todayList = []
        const tomorrowList = []
        for (let i = 0; i < openTasks.count; i++) {
            const t = openTasks.get(i)
            if (t.reminded === _today || (t.due !== _today && t.due !== tomorrow))
                continue
            (t.due === _today ? todayList : tomorrowList).push({ text: t.text, priority: t.priority })
            openTasks.setProperty(i, "reminded", _today)
        }
        if (todayList.length === 0 && tomorrowList.length === 0)
            return
        Notifier.toast(..._toastText(todayList, tomorrowList))
        _saveTimer.restart()
    }

    // Title and text of the reminder toast, high priority first
    function _toastText(todayList, tomorrowList) {
        const names = list => list.map((t, i) => ({ t, i })).sort((a, b) => b.t.priority - a.t.priority || a.i - b.i)
            .map(x => x.t.text)
        const lines = list => list.length <= 4 ? list : list.slice(0, 3).concat(qsTr("and %1 more").arg(list.length - 3))
        const todayNames = names(todayList)
        const tomorrowNames = names(tomorrowList)
        if (tomorrowNames.length === 0)
            return [todayNames.length === 1 ? qsTr("Due today") : qsTr("%1 tasks due today").arg(todayNames.length),
                lines(todayNames).join("\n")]
        if (todayNames.length === 0)
            return [tomorrowNames.length === 1 ? qsTr("Due tomorrow")
                : qsTr("%1 tasks due tomorrow").arg(tomorrowNames.length), lines(tomorrowNames).join("\n")]
        return [qsTr("Due today and tomorrow"),
            qsTr("Today: %1").arg(todayNames.join(", ")) + "\n" + qsTr("Tomorrow: %1").arg(tomorrowNames.join(", "))]
    }
}
