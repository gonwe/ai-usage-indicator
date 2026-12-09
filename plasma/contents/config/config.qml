import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "来源设置"
        icon: "view-statistics"
        source: "config/GeneralConfig.qml"
    }
    ConfigCategory {
        name: "凭据设置"
        icon: "dialog-password"
        source: "config/CredentialsConfig.qml"
    }
}
