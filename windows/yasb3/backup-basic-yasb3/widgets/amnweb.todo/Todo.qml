pragma ComponentBehavior: Bound

// Todo: tasks on the bar, split into Open and Completed. Right-click a task, or use its ... button, to edit it, set its
// date or priority, or delete it.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root

    component Icons: QtObject {
        property string todo
        property string more
        property string previous
        property string next
        property string expand
        property string collapse
    }

    component Settings: QtObject {
        required property Theme theme

        // The file the tasks are saved in, of any name; "" for todo.json in %LOCALAPPDATA%\YASB\data\amnweb.todo
        property string file: ""
        // Text beside the icon; {open} open tasks, {overdue} overdue ones. "" for the icon alone
        property string label: "{open}"
        property bool hideEmptyLabel: true
        // A toast once a day for tasks due today or tomorrow
        property bool reminders: true
        property bool tooltip: true
        // Keys that open the popup, such as "alt+shift+t"; "" for none
        property string hotkey: ""
        // How a due date other than yesterday, today or tomorrow is shown
        property string dateFormat: "d MMM"
        property color textColor: theme.colors.text
        property color overdueColor: theme.colors.warning
        property font font
        property font iconFont
        iconFont.family: theme.bar.iconFont.family
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        property int iconSize: theme.bar.iconFont.pixelSize
        readonly property Icons icons: Icons {
            todo: "\uf7ec"
            more: "\ue712"
            previous: "\ue76b"
            next: "\ue76c"
            expand: "\ue70d"
            collapse: "\ue70e"
        }
        property int popupWidth: 380
        property int listMaxHeight: 420
        property color popupColor: theme.popup.background
        property color popupBorderColor: theme.popup.border
        property color popupTextColor: theme.colors.text
        property color popupSecondaryTextColor: theme.colors.textSecondary
        property color popupTertiaryTextColor: theme.colors.textTertiary
        property color popupHoverColor: theme.colors.hover
        // The Open and Completed buttons: the one that is on, and the other under the pointer
        property color viewSelectedColor: theme.colors.selected
        property color viewHoverColor: theme.colors.pressed
        property color todayColor: theme.colors.accent
        property color onAccentColor: theme.colors.textOnAccent
        property color highColor: theme.colors.critical
        property color lowColor: theme.colors.warning
        // Space for the date at the end of a task, so dates line up
        property int dateWidth: 56
        property real popupRadius: theme.popup.radius
        property real popupGap: theme.popup.gap
        // Where the popup opens, in pixels from the screen's top and right edges; -1 for next to the widget
        property int popupTop: -1
        property int popupRight: -1
        property int popupOpenDuration: theme.popup.openDuration
        property int popupCloseDuration: theme.popup.closeDuration
        property font popupFont
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        property font popupTitleFont
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        property font groupFont
        groupFont.family: theme.popup.font.family
        groupFont.pixelSize: 12
        groupFont.weight: 600
        property font smallFont
        smallFont.family: theme.popup.font.family
        smallFont.pixelSize: 11
        property font popupIconFont
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        property int menuWidth: 190
        property color menuColor: theme.menu.background
        property color menuBorderColor: theme.menu.border
        property color menuTextColor: theme.colors.text
        property real menuRadius: theme.menu.radius
        property font menuFont: theme.menu.font
        property int menuOpenDuration: theme.menu.openDuration
    }

    // Open or Completed: a small toggle with a quiet background when on
    component ViewButton: ToolButton {
        id: viewButton

        property color selectedColor
        property color hoverColor
        property color textColor
        property color offTextColor

        checkable: true
        autoExclusive: true
        leftPadding: 10
        rightPadding: 10
        topPadding: 4
        bottomPadding: 4
        implicitHeight: 26

        background: Rectangle {
            radius: 4
            color: viewButton.checked ? viewButton.selectedColor
                : viewButton.hovered ? viewButton.hoverColor : "transparent"
        }

        contentItem: Text {
            text: viewButton.text
            textFormat: Text.PlainText
            verticalAlignment: Text.AlignVCenter
            color: viewButton.checked || viewButton.hovered ? viewButton.textColor : viewButton.offTextColor
            font: viewButton.font
        }
    }

    // A menu in the widget's look; it's drawn in the popup, so it can't show where it was last
    component WidgetMenu: Menu {
        popupType: Popup.Item
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: root.settings.menuOpenDuration; easing.type: Easing.OutCubic }
        }
        topInset: 0
        leftInset: 0
        rightInset: 0
        bottomInset: 0
        font: root.settings.menuFont
        palette.active.text: root.settings.menuTextColor
        palette.inactive.text: root.settings.menuTextColor

        background: Rectangle {
            implicitWidth: root.settings.menuWidth
            radius: root.settings.menuRadius
            color: root.settings.menuColor
            border.color: root.settings.menuBorderColor
        }
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    readonly property string edge: bar.edge
    readonly property int openCount: TodoStore.openCount
    readonly property int overdueCount: TodoStore.overdueCount
    property string editingUid: ""
    // The task whose date the calendar sets, or "" while the tasks show
    property string pickingUid: ""
    property string pickingDue: ""
    property string pickingText: ""
    property int pickerMonth: 0
    property int pickerYear: 0
    // The task editor while a task is edited
    property TextArea activeEditor: null
    // Tasks opened to show all of their text
    property list<string> expandedUids: []

    function dueLabel(due: string): string {
        if (due === TodoStore.today)
            return qsTr("Today")
        if (due === TodoStore.tomorrow)
            return qsTr("Tomorrow")
        if (due === TodoStore.yesterday)
            return qsTr("Yesterday")
        return Qt.formatDate(TodoStore.toDate(due), settings.dateFormat)
    }

    function groupTitle(group: string): string {
        return group === "overdue" ? qsTr("Overdue") : group === "today" ? qsTr("Today")
            : group === "upcoming" ? qsTr("Upcoming") : qsTr("No date")
    }

    function addTask(input: string): bool {
        const text = input.replace(/\s+/g, " ").trim()
        if (text === "")
            return false
        TodoStore.add(text)
        openTab.checked = true
        return true
    }

    function commitEdit() {
        if (editingUid === "")
            return
        const value = activeEditor ? activeEditor.text.replace(/\s+/g, " ").trim() : ""
        if (value !== "")
            TodoStore.setText(editingUid, value)
        editingUid = ""
        activeEditor = null
    }

    function cancelEdit() {
        editingUid = ""
        activeEditor = null
    }

    function toggleExpanded(uid: string) {
        expandedUids = expandedUids.includes(uid) ? expandedUids.filter(u => u !== uid) : expandedUids.concat(uid)
    }

    // Opens menu at x, y in anchor, or ending at aboveY when the panel has no room below. The popup's window is larger
    // than its panel, and Qt keeps an item menu inside the window only, so the menu is kept inside the panel here
    function popupInPanel(menu: Menu, anchor: Item, x: real, y: real, aboveY: real) {
        const corner = anchor.mapToItem(surface, x, y)
        const left = x - Math.max(0, corner.x + menu.implicitWidth - surface.width)
        const fits = corner.y + menu.implicitHeight <= surface.height
        menu.popup(anchor, left, fits ? y : aboveY - menu.implicitHeight)
    }

    // Opens the task's menu at x, y in anchor, or above aboveY when it doesn't fit below; again for the same task closes it
    function openMenu(uid: string, anchor: Item, x: real, y: real, aboveY: real) {
        if (taskMenu.visible && taskMenu.uid === uid) {
            taskMenu.close()
            return
        }
        commitEdit()
        const t = TodoStore.task(uid)
        if (t === null)
            return
        taskMenu.uid = uid
        dueToday.checked = t.due === TodoStore.today
        dueTomorrow.checked = t.due === TodoStore.tomorrow
        duePick.checked = t.due !== "" && !dueToday.checked && !dueTomorrow.checked
        dueNone.checked = t.due === ""
        priorityHigh.checked = t.priority === 2
        priorityLow.checked = t.priority === 1
        priorityNone.checked = t.priority === 0
        popupInPanel(taskMenu, anchor, x, y, aboveY)
    }

    // Shows the calendar for a task, on the month of its date or this month
    function openPicker(uid: string) {
        const t = TodoStore.task(uid)
        if (t === null)
            return
        pickingDue = t.due
        pickingText = t.text
        const shown = TodoStore.toDate(pickingDue !== "" ? pickingDue : TodoStore.today)
        pickerMonth = shown.getMonth()
        pickerYear = shown.getFullYear()
        pickingUid = uid
    }

    function pickDate(year: int, month: int, day: int) {
        TodoStore.setDue(pickingUid, TodoStore.dateKey(new Date(year, month, day)))
        pickingUid = ""
    }

    function shiftPickerMonth(step: int) {
        const d = new Date(pickerYear, pickerMonth + step, 1)
        pickerMonth = d.getMonth()
        pickerYear = d.getFullYear()
    }

    // Opens the text menu for a field at the pointer
    function openFieldMenu(target: Item, at: point) {
        fieldMenu.target = target
        popupInPanel(fieldMenu, target, at.x, at.y, at.y)
    }

    function placePopup() {
        const start = mapToGlobal(0, 0)
        const gap = settings.popupGap
        let px = edge === "left" ? start.x + width + gap
            : edge === "right" ? start.x - popup.width - gap : start.x + (width - popup.width) / 2
        let py = edge === "top" ? start.y + height + gap
            : edge === "bottom" ? start.y - popup.height - gap : start.y + (height - popup.height) / 2
        const screen = root.Screen
        if (settings.popupRight >= 0)
            px = screen.virtualX + screen.width - popup.width - settings.popupRight
        if (settings.popupTop >= 0)
            py = screen.virtualY + settings.popupTop
        px = Math.max(screen.virtualX + 8, Math.min(px, screen.virtualX + screen.width - popup.width - 8))
        py = Math.max(screen.virtualY + 8, Math.min(py, screen.virtualY + screen.desktopAvailableHeight - popup.height - 8))
        popup.x = Math.round(px)
        popup.y = Math.round(py)
    }

    function togglePopup() {
        if (popup.visible) {
            popup.close()
            return
        }
        placePopup()
        popup.open()
        field.forceActiveFocus()
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Todo: %1 open").arg(openCount)
    Accessible.onPressAction: togglePopup()
    Keys.onReturnPressed: togglePopup()
    Keys.onSpacePressed: togglePopup()

    Component.onCompleted: {
        TodoStore.reminders = settings.reminders
        TodoStore.use(settings.file)
    }
    Component.onDestruction: popup.hide()

    Connections {
        target: root.settings
        function onFileChanged() { TodoStore.use(root.settings.file) }
        function onRemindersChanged() { TodoStore.reminders = root.settings.reminders }
    }

    Hotkey {
        keys: root.settings.hotkey
        onActivated: root.togglePopup()
    }

    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (!root.Window.window?.visible)
                popup.hide()
        }
        function onXChanged() { if (popup.visible) root.placePopup() }
        function onYChanged() { if (popup.visible) root.placePopup() }
    }

    Connections {
        target: popup
        function onHeightChanged() { if (popup.visible) root.placePopup() }
    }

    Row {
        id: row

        height: parent.height
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.settings.icons.todo
            textFormat: Text.PlainText
            color: root.overdueCount > 0 ? root.settings.overdueColor : root.settings.textColor
            font.family: root.settings.iconFont.family
            font.weight: root.settings.iconFont.weight
            font.variableAxes: root.settings.iconFont.variableAxes
            font.pixelSize: root.settings.iconSize
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== "" && !(root.settings.hideEmptyLabel && root.openCount === 0)
            text: root.settings.label.replace("{open}", root.openCount).replace("{overdue}", root.overdueCount)
            textFormat: Text.PlainText
            color: root.overdueCount > 0 ? root.settings.overdueColor : root.settings.textColor
            font: root.settings.font
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    ToolTip {
        popupType: Popup.Window
        visible: root.settings.tooltip && area.containsMouse && !popup.visible
        delay: 400
        text: root.overdueCount > 0 ? qsTr("%1 open, %2 overdue").arg(root.openCount).arg(root.overdueCount)
            : qsTr("%1 open").arg(root.openCount)
        y: root.edge === "bottom" ? -implicitHeight - root.settings.popupGap : root.height + root.settings.popupGap
    }

    // One task in a list; group is "done" for a completed task
    Component {
        id: taskRow

        ItemDelegate {
            id: task

            required property string uid
            required text
            required property string due
            required property int priority
            required property string group
            readonly property bool done: group === "done"
            readonly property bool editing: root.editingUid === uid
            readonly property bool active: (hovered && !editing) || (taskMenu.visible && taskMenu.uid === uid)
            readonly property bool showDate: due !== "" && group !== "today"
            readonly property bool expanded: root.expandedUids.includes(uid)
            // True while the row slides open or closed
            property bool sliding: false

            function toggleExpanded() {
                sliding = true
                root.toggleExpanded(uid)
            }

            width: ListView.view.width
            leftInset: 8
            rightInset: 8
            topInset: 1
            bottomInset: 1
            leftPadding: 16
            rightPadding: 12
            topPadding: 6
            bottomPadding: 6
            hoverEnabled: true
            focusPolicy: Qt.NoFocus
            clip: true
            onDoubleClicked: root.editingUid = uid

            Behavior on implicitHeight {
                enabled: task.sliding

                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                    onRunningChanged: {
                        if (!running)
                            task.sliding = false
                    }
                }
            }

            background: Rectangle {
                radius: 4
                color: task.active ? root.settings.popupHoverColor : "transparent"
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: root.openMenu(task.uid, task, point.position.x, point.position.y, point.position.y)
            }

            contentItem: RowLayout {
                spacing: 8

                // Sized to its box; the task's name is a Text of its own, so a click on it doesn't complete the task
                CheckBox {
                    Layout.alignment: Qt.AlignTop
                    leftPadding: 0
                    rightPadding: 0
                    topPadding: 0
                    bottomPadding: 0
                    implicitWidth: implicitIndicatorWidth
                    implicitHeight: implicitIndicatorHeight
                    checked: task.done
                    Accessible.name: task.text
                    onToggled: TodoStore.setDone(task.uid, checked)
                }

                // The task's text: one line, or all of it while the task is open
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    visible: !task.editing
                    spacing: 2

                    RowLayout {
                        spacing: 8

                        Text {
                            id: taskName

                            Layout.fillWidth: true
                            Layout.minimumHeight: 20
                            text: task.text
                            textFormat: Text.PlainText
                            wrapMode: task.expanded ? Text.Wrap : Text.NoWrap
                            elide: task.expanded ? Text.ElideNone : Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            color: task.done ? root.settings.popupSecondaryTextColor : root.settings.popupTextColor
                            font: root.settings.popupFont
                        }

                        // Shown on tasks too long for one line
                        ToolButton {
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            visible: taskName.truncated && !task.expanded
                            leftPadding: 4
                            rightPadding: 4
                            topPadding: 4
                            bottomPadding: 4
                            text: root.settings.icons.expand
                            font.family: root.settings.popupIconFont.family
                            font.weight: root.settings.popupIconFont.weight
                            font.variableAxes: root.settings.popupIconFont.variableAxes
                            font.pixelSize: 10
                            palette.buttonText: root.settings.popupSecondaryTextColor
                            Accessible.name: qsTr("Show more")
                            onClicked: task.toggleExpanded()
                        }

                        // The date keeps its space when empty, so dates line up on every row
                        Text {
                            Layout.preferredWidth: root.settings.dateWidth
                            Layout.preferredHeight: 20
                            Layout.alignment: Qt.AlignTop
                            visible: !task.expanded
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                            text: task.showDate ? root.dueLabel(task.due) : ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: task.group === "overdue" ? root.settings.overdueColor : root.settings.popupTertiaryTextColor
                            font: root.settings.smallFont
                        }
                    }

                    // Under an open task: its date, and the arrow that closes it
                    RowLayout {
                        visible: task.expanded
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: task.showDate ? root.dueLabel(task.due) : ""
                            textFormat: Text.PlainText
                            color: task.group === "overdue" ? root.settings.overdueColor : root.settings.popupTertiaryTextColor
                            font: root.settings.smallFont
                        }

                        ToolButton {
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            leftPadding: 4
                            rightPadding: 4
                            topPadding: 4
                            bottomPadding: 4
                            text: root.settings.icons.collapse
                            font.family: root.settings.popupIconFont.family
                            font.weight: root.settings.popupIconFont.weight
                            font.variableAxes: root.settings.popupIconFont.variableAxes
                            font.pixelSize: 10
                            palette.buttonText: root.settings.popupSecondaryTextColor
                            Accessible.name: qsTr("Show less")
                            onClicked: task.toggleExpanded()
                        }
                    }
                }

                TextArea {
                    id: editor

                    // fieldMenu replaces Qt's own text menu
                    ContextMenu.menu: null

                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onPressedChanged: {
                            if (pressed === (Application.styleHints.contextMenuTrigger === Qt.ContextMenuTrigger.Press))
                                root.openFieldMenu(editor, point.position)
                        }
                    }

                    Layout.fillWidth: true
                    visible: task.editing
                    wrapMode: TextEdit.Wrap
                    color: root.settings.popupTextColor
                    font: root.settings.popupFont
                    Accessible.name: qsTr("Task")
                    onVisibleChanged: {
                        if (!visible)
                            return
                        text = task.text
                        root.activeEditor = editor
                        forceActiveFocus()
                        selectAll()
                    }
                    // Enter saves; a task is one line of text
                    Keys.onReturnPressed: root.commitEdit()
                    Keys.onEnterPressed: root.commitEdit()
                    // Escape cancels the edit instead of closing the popup
                    Keys.onShortcutOverride: (event) => event.accepted = event.key === Qt.Key_Escape
                    Keys.onEscapePressed: (event) => {
                        root.cancelEdit()
                        event.accepted = true
                    }
                }

                // The priority mark, or the menu button while the task is hovered
                Item {
                    Layout.alignment: Qt.AlignTop
                    visible: !task.editing
                    implicitWidth: 20
                    implicitHeight: 20

                    Rectangle {
                        anchors.centerIn: parent
                        visible: moreButton.opacity === 0 && !task.done && task.priority > 0
                        width: 3
                        height: 14
                        radius: 1.5
                        color: task.priority === 2 ? root.settings.highColor : root.settings.lowColor
                        Accessible.role: Accessible.StaticText
                        Accessible.name: task.priority === 2 ? qsTr("High priority") : qsTr("Low priority")
                    }

                    ToolButton {
                        id: moreButton

                        anchors.fill: parent
                        leftPadding: 4
                        rightPadding: 4
                        topPadding: 4
                        bottomPadding: 4
                        opacity: task.active || visualFocus ? 1 : 0
                        text: root.settings.icons.more
                        font.family: root.settings.popupIconFont.family
                        font.weight: root.settings.popupIconFont.weight
                        font.variableAxes: root.settings.popupIconFont.variableAxes
                        font.pixelSize: 12
                        palette.buttonText: root.settings.popupSecondaryTextColor
                        Accessible.name: qsTr("Task menu")
                        onClicked: root.openMenu(task.uid, moreButton, moreButton.width - taskMenu.implicitWidth,
                            moreButton.height, 0)
                    }
                }
            }
        }
    }

    // A list of tasks in the popup, with a message when it's empty
    component TaskList: ListView {
        property string emptyText

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(Math.max(contentHeight, emptyMessage.implicitHeight), root.settings.listMaxHeight)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        delegate: taskRow
        // The scroll bar sits in the rows' 8 px margin at the right
        ScrollBar.vertical: ScrollBar {}
        footer: Item {
            height: 10
        }
        // A menu belongs to the row it opened from, which may scroll away
        onMovementStarted: taskMenu.close()

        Text {
            id: emptyMessage

            width: parent.width
            topPadding: 24
            bottomPadding: 14
            visible: parent.count === 0
            horizontalAlignment: Text.AlignHCenter
            text: parent.emptyText
            textFormat: Text.PlainText
            color: root.settings.popupSecondaryTextColor
            font: root.settings.popupFont
        }
    }

    BackdropPopup {
        id: popup

        property real reveal: 0

        title: qsTr("Todo")
        width: root.settings.popupWidth
        height: popupContent.implicitHeight
        anchor: root
        font: root.settings.popupFont
        theme: root.theme
        backdropItem: surface
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: root.settings.popupOpenDuration; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: root.settings.popupCloseDuration; easing.type: Easing.InCubic }
        onVisibleChanged: {
            if (visible)
                return
            reveal = 0
            root.commitEdit()
            root.pickingUid = ""
            root.expandedUids = []
            // The menus are drawn in the popup and would show again with it
            taskMenu.close()
            fieldMenu.close()
        }

        Rectangle {
            id: surface

            anchors.fill: parent
            radius: root.settings.popupRadius
            color: root.settings.popupColor
            border.width: 1
            border.color: root.settings.popupBorderColor
            opacity: popup.reveal
            scale: 0.85 + popup.reveal * 0.15
            transformOrigin: root.edge === "bottom" ? Item.Bottom : Item.Top

            ColumnLayout {
                id: popupContent

                width: parent.width
                spacing: 0

                Text {
                    Layout.leftMargin: 16
                    Layout.topMargin: 14
                    Layout.bottomMargin: 10
                    text: qsTr("Todo")
                    textFormat: Text.PlainText
                    color: root.settings.popupTextColor
                    font: root.settings.popupTitleFont
                }

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.bottomMargin: 8
                    visible: TodoStore.error !== ""
                    text: TodoStore.error
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    color: root.settings.highColor
                    font: root.settings.smallFont
                }

                TextField {
                    id: field

                    // fieldMenu replaces Qt's own text menu
                    ContextMenu.menu: null

                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onPressedChanged: {
                            if (pressed === (Application.styleHints.contextMenuTrigger === Qt.ContextMenuTrigger.Press))
                                root.openFieldMenu(field, point.position)
                        }
                    }

                    Layout.fillWidth: true
                    Layout.leftMargin: 12
                    Layout.rightMargin: 12
                    placeholderText: qsTr("Add a task")
                    color: root.settings.popupTextColor
                    placeholderTextColor: root.settings.popupTertiaryTextColor
                    font: root.settings.popupFont
                    Accessible.name: qsTr("New task")
                    onAccepted: {
                        if (root.addTask(text))
                            clear()
                    }
                }

                // The calendar for a task's date, in place of the tasks while it shows
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 12
                    Layout.rightMargin: 12
                    Layout.topMargin: 10
                    Layout.bottomMargin: 12
                    visible: root.pickingUid !== ""
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                        text: qsTr("Due date for %1").arg(root.pickingText)
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: root.settings.popupSecondaryTextColor
                        font: root.settings.smallFont
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        ToolButton {
                            text: root.settings.icons.previous
                            font.family: root.settings.popupIconFont.family
                            font.pixelSize: 12
                            Accessible.name: qsTr("Previous month")
                            onClicked: root.shiftPickerMonth(-1)
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: grid.title
                            textFormat: Text.PlainText
                            color: root.settings.popupTextColor
                            font: root.settings.groupFont
                        }

                        ToolButton {
                            text: root.settings.icons.next
                            font.family: root.settings.popupIconFont.family
                            font.pixelSize: 12
                            Accessible.name: qsTr("Next month")
                            onClicked: root.shiftPickerMonth(1)
                        }
                    }

                    DayOfWeekRow {
                        Layout.fillWidth: true
                        locale: grid.locale

                        delegate: Text {
                            required property var model

                            horizontalAlignment: Text.AlignHCenter
                            text: model.shortName
                            textFormat: Text.PlainText
                            color: root.settings.popupTertiaryTextColor
                            font: root.settings.smallFont
                        }
                    }

                    MonthGrid {
                        id: grid

                        Layout.fillWidth: true
                        month: root.pickerMonth
                        year: root.pickerYear
                        locale: Qt.locale()

                        delegate: Item {
                            id: day

                            required property var model
                            readonly property bool selected:
                                TodoStore.dateKey(new Date(model.year, model.month, model.day)) === root.pickingDue
                            readonly property bool inMonth: model.month === grid.month

                            implicitWidth: 36
                            implicitHeight: 32
                            Accessible.role: Accessible.Button
                            Accessible.name: grid.locale.toString(model.date, Locale.LongFormat)
                            Accessible.onPressAction: root.pickDate(model.year, model.month, model.day)

                            Rectangle {
                                anchors.centerIn: parent
                                width: 30
                                height: 30
                                radius: 15
                                color: day.selected ? root.settings.todayColor
                                    : dayArea.containsMouse ? root.settings.popupHoverColor : "transparent"
                                border.width: day.model.today && !day.selected ? 1 : 0
                                border.color: root.settings.todayColor
                            }

                            Text {
                                anchors.centerIn: parent
                                text: day.model.day
                                textFormat: Text.PlainText
                                color: day.selected ? root.settings.onAccentColor
                                    : day.inMonth ? root.settings.popupTextColor : root.settings.popupTertiaryTextColor
                                font: root.settings.popupFont
                            }

                            MouseArea {
                                id: dayArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.pickDate(day.model.year, day.model.month, day.model.day)
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Item {
                            Layout.fillWidth: true
                        }

                        Button {
                            flat: true
                            text: qsTr("Cancel")
                            onClicked: root.pickingUid = ""
                        }
                    }
                }

                // Open and Completed: one of the two buttons is always on
                RowLayout {
                    id: tabs

                    readonly property int currentIndex: openTab.checked ? 0 : 1

                    visible: root.pickingUid === ""
                    Layout.leftMargin: 12
                    Layout.topMargin: 10
                    Layout.bottomMargin: 4
                    spacing: 4

                    ViewButton {
                        id: openTab

                        text: TodoStore.openCount > 0 ? qsTr("Open  %1").arg(TodoStore.openCount) : qsTr("Open")
                        selectedColor: root.settings.viewSelectedColor
                        hoverColor: root.settings.viewHoverColor
                        textColor: root.settings.popupTextColor
                        offTextColor: root.settings.popupSecondaryTextColor
                        font: root.settings.popupFont
                        checked: true
                    }

                    ViewButton {
                        text: TodoStore.doneCount > 0 ? qsTr("Completed  %1").arg(TodoStore.doneCount) : qsTr("Completed")
                        selectedColor: root.settings.viewSelectedColor
                        hoverColor: root.settings.viewHoverColor
                        textColor: root.settings.popupTextColor
                        offTextColor: root.settings.popupSecondaryTextColor
                        font: root.settings.popupFont
                    }
                }

                // Open tasks under a heading for each group
                TaskList {
                    visible: root.pickingUid === "" && tabs.currentIndex === 0
                    model: TodoStore.openTasks
                    emptyText: qsTr("Nothing to do")
                    section.property: "group"
                    section.delegate: Item {
                        required property string section

                        width: ListView.view.width
                        implicitHeight: 40

                        Text {
                            x: 16
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            text: root.groupTitle(parent.section)
                            textFormat: Text.PlainText
                            color: parent.section === "overdue" ? root.settings.overdueColor
                                : parent.section === "today" ? root.settings.todayColor : root.settings.popupSecondaryTextColor
                            font: root.settings.groupFont
                        }
                    }
                }

                TaskList {
                    visible: root.pickingUid === "" && tabs.currentIndex === 1
                    model: TodoStore.doneTasks
                    emptyText: qsTr("No completed tasks")
                    header: Control {
                        width: ListView.view.width
                        visible: TodoStore.doneCount > 0
                        height: visible ? implicitHeight : 0
                        leftPadding: 16
                        rightPadding: 8
                        topPadding: 4

                        contentItem: RowLayout {
                            Text {
                                Layout.fillWidth: true
                                text: qsTr("%1 completed").arg(TodoStore.doneCount)
                                textFormat: Text.PlainText
                                color: root.settings.popupSecondaryTextColor
                                font: root.settings.groupFont
                            }

                            Button {
                                flat: true
                                text: qsTr("Clear all")
                                font: root.settings.smallFont
                                onClicked: TodoStore.clearDone()
                            }
                        }
                    }
                }
            }

            // While a task is edited, a press outside its editor saves it, then reaches what was pressed
            MouseArea {
                anchors.fill: parent
                z: 10
                enabled: root.editingUid !== ""
                onPressed: (mouse) => {
                    const editor = root.activeEditor
                    const p = editor ? mapToItem(editor, mouse.x, mouse.y) : Qt.point(-1, -1)
                    if (!editor || p.x < 0 || p.y < 0 || p.x > editor.width || p.y > editor.height)
                        root.commitEdit()
                    mouse.accepted = false
                }
            }

            WidgetMenu {
                id: fieldMenu

                // A TextField or a TextArea
                property var target
                readonly property bool selected: (target?.selectedText.length ?? 0) > 0

                // The field gets the keyboard back when it closes
                onClosed: target?.forceActiveFocus()

                MenuItem {
                    text: qsTr("Undo")
                    enabled: fieldMenu.target?.canUndo ?? false
                    onTriggered: fieldMenu.target.undo()
                }
                MenuItem {
                    text: qsTr("Redo")
                    enabled: fieldMenu.target?.canRedo ?? false
                    onTriggered: fieldMenu.target.redo()
                }
                MenuSeparator {}
                MenuItem {
                    text: qsTr("Cut")
                    enabled: fieldMenu.selected
                    onTriggered: fieldMenu.target.cut()
                }
                MenuItem {
                    text: qsTr("Copy")
                    enabled: fieldMenu.selected
                    onTriggered: fieldMenu.target.copy()
                }
                MenuItem {
                    text: qsTr("Paste")
                    enabled: fieldMenu.target?.canPaste ?? false
                    onTriggered: fieldMenu.target.paste()
                }
                MenuSeparator {}
                MenuItem {
                    text: qsTr("Select all")
                    enabled: (fieldMenu.target?.length ?? 0) > 0
                    onTriggered: fieldMenu.target.selectAll()
                }
            }

            WidgetMenu {
                id: taskMenu

                property string uid

                // A press on the button that opened it is left to the button, which closes it again
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                MenuItem {
                    text: qsTr("Edit")
                    onTriggered: root.editingUid = taskMenu.uid
                }
                MenuSeparator {}
                MenuItem {
                    id: dueToday

                    text: qsTr("Today")
                    checkable: true
                    onTriggered: TodoStore.setDue(taskMenu.uid, TodoStore.today)
                }
                MenuItem {
                    id: dueTomorrow

                    text: qsTr("Tomorrow")
                    checkable: true
                    onTriggered: TodoStore.setDue(taskMenu.uid, TodoStore.tomorrow)
                }
                MenuItem {
                    id: duePick

                    text: qsTr("Pick a date…")
                    checkable: true
                    onTriggered: root.openPicker(taskMenu.uid)
                }
                MenuItem {
                    id: dueNone

                    text: qsTr("No date")
                    checkable: true
                    onTriggered: TodoStore.setDue(taskMenu.uid, "")
                }
                MenuSeparator {}
                MenuItem {
                    id: priorityHigh

                    text: qsTr("High priority")
                    checkable: true
                    onTriggered: TodoStore.setPriority(taskMenu.uid, 2)
                }
                MenuItem {
                    id: priorityLow

                    text: qsTr("Low priority")
                    checkable: true
                    onTriggered: TodoStore.setPriority(taskMenu.uid, 1)
                }
                MenuItem {
                    id: priorityNone

                    text: qsTr("No priority")
                    checkable: true
                    onTriggered: TodoStore.setPriority(taskMenu.uid, 0)
                }
                MenuSeparator {}
                // The menu's parent is a button in the task's row, so it closes before the row goes
                MenuItem {
                    text: qsTr("Delete")
                    onTriggered: {
                        const uid = taskMenu.uid
                        taskMenu.close()
                        TodoStore.remove(uid)
                    }
                }
            }
        }
    }
}
