import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case en, ru

    var id: String { rawValue }

    var nativeName: String {
        switch self {
        case .en: return "English"
        case .ru: return "Русский"
        }
    }

    var strings: Strings {
        switch self {
        case .en: return .en
        case .ru: return .ru
        }
    }
}

struct Strings {
    let subtitle: String
    let turnOnAt: String
    let fanSpeed: String
    let rpm: String
    let helperNeeded: String
    let installing: String
    let enableControl: String
    let updating: String
    let helperOutdated: String
    let helperActive: String
    let remove: String
    let removeHelp: String
    let quit: String
    let cpu: String
    let fansAtMax: String
    let maxMode: String
    let macOSControls: String
    let coolingPrefix: String
    let thresholdPrefix: String
    let fanShort: String
    let modeSystem: String
    let modeAuto: String
    let modeMax: String
    let noHelperFiles: String
    let actionFailed: String
    let settings: String
    let mode: String
    let language: String
    let appearance: String
    let transparency: String
    let version: String
    let helper: String
    let notInstalled: String
    let install: String
    let working: String
    let updates: String
    let check: String
    let checking: String
    let upToDate: String
    let checkFailed: String
    let installFailed: String
    let updatePrefix: String
    let availablePrefix: String

    func cooling(_ rpm: Double) -> String { "\(coolingPrefix) · \(Int(rpm)) \(self.rpm)" }
    func threshold(_ t: Double) -> String { "\(thresholdPrefix) \(Int(t)) °C" }
    func updateTo(_ v: String) -> String { "\(updatePrefix) \(v)" }
    func updateAvailable(_ v: String) -> String { "\(availablePrefix) \(v)" }
    func fan(_ n: Int) -> String { "\(fanShort) \(n)" }

    static let en = Strings(
        subtitle: "CPU cooling",
        turnOnAt: "Turn on at",
        fanSpeed: "Fan speed",
        rpm: "rpm",
        helperNeeded: "To control the fans, FanControl needs a helper with administrator rights. macOS will ask for your password once.",
        installing: "Installing…",
        enableControl: "Enable fan control",
        updating: "Updating…",
        helperOutdated: "Helper is outdated — update",
        helperActive: "Helper active",
        remove: "Remove",
        removeHelp: "Stop and remove the background service",
        quit: "Quit",
        cpu: "CPU",
        fansAtMax: "Fans at maximum",
        maxMode: "Max mode",
        macOSControls: "Controlled by macOS",
        coolingPrefix: "Cooling",
        thresholdPrefix: "Threshold",
        fanShort: "Fan",
        modeSystem: "System",
        modeAuto: "Auto",
        modeMax: "Max",
        noHelperFiles: "Helper files are missing from the app bundle",
        actionFailed: "Couldn't complete the action",
        settings: "Settings",
        mode: "Mode",
        language: "Language",
        appearance: "Appearance",
        transparency: "Transparency",
        version: "Version",
        helper: "Helper",
        notInstalled: "Not installed",
        install: "Install",
        working: "Working…",
        updates: "Updates",
        check: "Check",
        checking: "Checking…",
        upToDate: "You have the latest version",
        checkFailed: "Couldn’t check for updates",
        installFailed: "Update failed. Download it from GitHub.",
        updatePrefix: "Update to",
        availablePrefix: "Available:"
    )

    static let ru = Strings(
        subtitle: "Охлаждение процессора",
        turnOnAt: "Включать при",
        fanSpeed: "Обороты",
        rpm: "об/мин",
        helperNeeded: "Чтобы управлять вентиляторами, нужен помощник с правами администратора. macOS один раз спросит пароль.",
        installing: "Установка…",
        enableControl: "Включить управление",
        updating: "Обновление…",
        helperOutdated: "Помощник устарел — обновить",
        helperActive: "Помощник активен",
        remove: "Удалить",
        removeHelp: "Остановить и удалить фоновую службу",
        quit: "Выйти",
        cpu: "ПРОЦЕССОР",
        fansAtMax: "Вентиляторы на максимуме",
        maxMode: "Режим «Максимум»",
        macOSControls: "Управляет macOS",
        coolingPrefix: "Охлаждение",
        thresholdPrefix: "Порог",
        fanShort: "Вент.",
        modeSystem: "Система",
        modeAuto: "Авто",
        modeMax: "Максимум",
        noHelperFiles: "В пакете приложения нет файлов помощника",
        actionFailed: "Не удалось выполнить",
        settings: "Настройки",
        mode: "Режим",
        language: "Язык",
        appearance: "Оформление",
        transparency: "Прозрачность",
        version: "Версия",
        helper: "Помощник",
        notInstalled: "Не установлен",
        install: "Установить",
        working: "Подождите…",
        updates: "Обновления",
        check: "Проверить",
        checking: "Проверяем…",
        upToDate: "Установлена последняя версия",
        checkFailed: "Не удалось проверить обновления",
        installFailed: "Не удалось обновить. Скачайте с GitHub.",
        updatePrefix: "Обновить до",
        availablePrefix: "Доступна версия"
    )
}
