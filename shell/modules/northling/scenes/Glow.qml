// Мягкое круглое свечение.
import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property color color: "white"
    property real size: 200

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillGradient: RadialGradient {
            centerX: root.size / 2
            centerY: root.size / 2
            focalX: centerX
            focalY: centerY
            centerRadius: root.size / 2

            GradientStop {
                position: 0
                color: root.color
            }
            GradientStop {
                position: 0.45
                color: Qt.alpha(root.color, root.color.a * 0.4)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(root.color, 0)
            }
        }

        PathAngleArc {
            centerX: root.size / 2
            centerY: root.size / 2
            radiusX: root.size / 2
            radiusY: root.size / 2
            startAngle: 0
            sweepAngle: 360
        }
    }
}
