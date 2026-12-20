import QtQuick
import QtQuick.Shapes

// A circular meter, as V2's progress_bar with progress_type: "circular" (size 14, thickness 2)
Item {
    id: ring

    property real value                 // 0 to 100
    property color color
    property color track
    property real thickness: 2

    implicitWidth: 14
    implicitHeight: 14

    Behavior on value { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: ring.track
            strokeWidth: ring.thickness
            fillColor: "transparent"
            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: (Math.min(ring.width, ring.height) - ring.thickness) / 2
                radiusY: radiusX
                startAngle: 0
                sweepAngle: 360
            }
        }

        ShapePath {
            strokeColor: ring.color
            strokeWidth: ring.thickness
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: (Math.min(ring.width, ring.height) - ring.thickness) / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 3.6 * Math.max(0, Math.min(100, ring.value))
            }
        }
    }
}
