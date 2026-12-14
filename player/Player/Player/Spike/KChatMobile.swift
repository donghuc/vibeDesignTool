import SwiftUI

// KChat Mobile: the component system of KChat's mobile app (Figma library "KChat - Mobile
// Library"). A product that extends "kchat-mobile" in its product.json draws these components;
// every other product never reaches them, so a KChat component may share a name with a
// Headless one. Colours and text styles come from the product's tokens (TokenStore).

enum KChatMobile {
    static let system = "kchat-mobile"
    /// The phone the screens are drawn for (iPhone 16, as the rest of the library).
    static let screenWidth: CGFloat = 393
    /// The components built so far, by the name screen files use.
    static let names: Set<String> = [
        "ListChat", "TopNav", "BottomNavigation", "Button", "ListUser",
        "CustomNavigation", "ItemList", "Field", "SectionTitle", "Toggle",
        "ChatMessage", "Reaction", "Timestamp", "SystemMessage", "ChatBar",
        "NotificationCard", "SubNotification", "TabBar", "Tag", "ProfileAction", "Input", "ButtonCall",
        "ChatAvatars", "CardFeed", "CardGathering", "InputVerification",
        "InputPin", "PinPad", "EmptyState", "EmojiBar", "ContextMenu", "MenuItem", "Modal", "ThreadItem", "GatheringPost",
        "RepliesLine", "SnackBar", "TextField", "JumpButton",
        "CallTopBar", "PipCall", "TopNavPin", "MessageStatus", "Sheet", "Hint", "Badge", "Checkbox", "Radio", "VerifiedBadge", "Tabs", "Tooltip", "Skeleton", "LabeledField", "VideoControls", "StandardNavigation", "InviteRow", "CommunityCard", "SearchBox", "DateElement", "BottomDock", "ProgressBar", "FloatingField", "CheckRow", "Stepper", "TimeTabs", "TagIcon", "CommunityAvatar", "NameField", "DayChip", "SetupCard", "AnnouncementCard",
    ]

    /// Components that place their "tap" event on one part (CallTopBar's name, InviteRow's row) or
    /// apply it themselves: the renderer does not wrap the whole node in it as well.
    static let ownsTap: Set<String> = [
        "CallTopBar", "TopNavPin", "InviteRow", "SetupCard", "AnnouncementCard",
        "JumpButton", "RepliesLine", "SnackBar", "CommunityCard", "DateElement", "TagIcon",
        "CommunityAvatar", "DayChip", "PipCall",
    ]

    /// A colour by token name (sem.*, comp.*, color.*), from the product's tokens.
    static func color(_ name: String) -> Color {
        TokenStore.color(name) ?? SemColor.all.first { $0.name == name }?.color ?? .clear
    }
}

/// The component systems a product is built on: the "extends" list of its product.json.
enum ComponentSystems {
    nonisolated(unsafe) private static var cache: [String: [String]] = [:]
    private static let lock = NSLock()

    /// Forgets what was read, so the next screen reads product.json again (once per request).
    static func reset() {
        lock.lock()
        cache.removeAll()
        lock.unlock()
    }

    static func of(_ productFolder: URL?) -> [String] {
        guard let productFolder else { return [] }
        lock.lock()
        defer { lock.unlock() }
        if let known = cache[productFolder.path] { return known }
        var found: [String] = []
        if let data = try? Data(contentsOf: productFolder.appendingPathComponent("product.json")),
           let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
           let list = root["extends"] as? [String] {
            found = list
        }
        cache[productFolder.path] = found
        return found
    }
}

private struct ComponentSystemsKey: EnvironmentKey {
    static let defaultValue: [String] = []
}

extension EnvironmentValues {
    /// The component systems of the product being drawn.
    var componentSystems: [String] {
        get { self[ComponentSystemsKey.self] }
        set { self[ComponentSystemsKey.self] = newValue }
    }
}

/// Draws a node with KChat Mobile's own view.
struct KChatMobileNode: View {
    let node: ScreenNode
    let context: RenderContext

    var body: some View {
        switch node.use {
        case "ListChat":
            KCListChat(
                type: context.string(node.props, "type") ?? "single",
                unread: context.bool(node.props, "unread"),
                name: context.string(node.props, "name") ?? "",
                time: context.string(node.props, "time") ?? "",
                message: context.string(node.props, "message") ?? "",
                sender: context.string(node.props, "sender"),
                messageIcon: context.string(node.props, "messageIcon"),
                pinned: context.bool(node.props, "pinned"),
                muted: context.bool(node.props, "muted"),
                count: context.string(node.props, "count"),
                images: [context.string(node.props, "image"), context.string(node.props, "image2"), context.string(node.props, "image3")],
                selectable: context.bool(node.props, "selectable"),
                checked: context.bool(node.props, "checked"),
                avatarIcon: context.string(node.props, "avatarIcon"),
                more: context.string(node.props, "more"),
                pressed: context.bool(node.props, "pressed"),
                events: node.events
            )
        case "Button":
            KCButton(
                type: context.string(node.props, "type") ?? "Primary",
                size: context.string(node.props, "size") ?? "M",
                intent: context.string(node.props, "intent") ?? "Default",
                label: context.string(node.props, "label"),
                icon: context.string(node.props, "icon"),
                iconOnly: context.bool(node.props, "iconOnly"),
                fullWidth: context.bool(node.props, "fullWidth"),
                disabled: context.bool(node.props, "disabled"),
                floating: context.bool(node.props, "floating"),
                iconColor: context.string(node.props, "iconColor"),
                iconRight: context.bool(node.props, "iconRight")
            )
        case "ListUser":
            KCListUser(
                type: context.string(node.props, "type") ?? "default",
                name: context.string(node.props, "name") ?? "",
                handle: context.string(node.props, "handle"),
                image: context.string(node.props, "image"),
                status: context.string(node.props, "status") ?? "none",
                checked: context.bool(node.props, "checked"),
                badge: context.string(node.props, "badge"),
                actionLabel: context.string(node.props, "actionLabel") ?? "Accept",
                direction: context.string(node.props, "direction") ?? "horizontal",
                disabled: context.bool(node.props, "disabled"),
                icon: context.string(node.props, "icon"),
                note: context.string(node.props, "note"),
                events: node.events
            )
        case "TopNav":
            KCTopNav(
                type: context.string(node.props, "type") ?? "chats-tab",
                title: context.string(node.props, "title") ?? "",
                image: context.string(node.props, "image"),
                trailIcon: context.string(node.props, "trailIcon") ?? "ic-line-edit-square",
                subtitle: context.string(node.props, "subtitle"),
                rightIcon: context.string(node.props, "rightIcon"),
                leadIcon: context.string(node.props, "leadIcon"),
                value: context.string(node.props, "value"),
                leadEvent: node.events["tapLead"],
                trailEvent: node.events["tapTrail"],
                events: node.events
            )
        case "BottomNavigation":
            KCBottomNavigation(
                active: context.string(node.props, "active") ?? "chats",
                image: context.string(node.props, "image"),
                activitiesCount: context.string(node.props, "activitiesCount"),
                youDot: context.bool(node.props, "youDot"),
                events: node.events
            )
        case "CustomNavigation":
            KCCustomNavigation(
                title: context.string(node.props, "title") ?? "",
                subtitle: context.string(node.props, "subtitle"),
                leftIcon: context.string(node.props, "leftIcon") ?? "ic-line-arrow-left",
                rightIcon: context.string(node.props, "rightIcon"),
                events: node.events
            )
        case "ItemList":
            KCItemList(
                type: context.string(node.props, "type") ?? "default",
                label: context.string(node.props, "label") ?? "",
                value: context.string(node.props, "value"),
                icon: context.string(node.props, "icon"),
                chevron: context.bool(node.props, "chevron"),
                on: context.bool(node.props, "checked"),
                fileType: context.string(node.props, "fileType") ?? "PDF",
                events: node.events,
                iconColor: context.string(node.props, "iconColor") ?? "sem.icon.brand",
                list: context.bool(node.props, "list")
            )
        case "Field":
            KCField(
                type: context.string(node.props, "type") ?? "default",
                label: context.string(node.props, "label") ?? "",
                icon: context.string(node.props, "icon"),
                value: context.string(node.props, "value"),
                on: context.bool(node.props, "checked"),
                tone: context.string(node.props, "tone") ?? "default",
                strong: context.bool(node.props, "strong"),
                medium: context.bool(node.props, "medium"),
                events: node.events
            )
        case "SectionTitle":
            KCSectionTitle(
                type: context.string(node.props, "type") ?? "default",
                text: context.string(node.props, "text") ?? "",
                arrow: context.bool(node.props, "arrow"),
                centered: context.bool(node.props, "centered"),
                spread: context.bool(node.props, "spread"),
                expanded: context.bool(node.props, "expanded"),
                action: context.string(node.props, "action"),
                actionEvent: node.events["tapAction"]
            )
        case "ChatMessage":
            KCChatMessage(
                type: context.string(node.props, "type") ?? "received",
                sender: context.string(node.props, "sender"),
                mention: context.string(node.props, "mention"),
                text: context.string(node.props, "text") ?? "",
                time: context.string(node.props, "time") ?? "",
                receipt: context.string(node.props, "receipt") ?? "seen",
                image: context.string(node.props, "image"),
                showAvatar: context.bool(node.props, "showAvatar", default: true),
                avatarSpace: context.bool(node.props, "avatarSpace", default: true),
                thread: context.string(node.props, "thread"),
                threadTime: context.string(node.props, "threadTime"),
                threadImages: [context.string(node.props, "threadImage"), context.string(node.props, "threadImage2"), context.string(node.props, "threadImage3")],
                photo: context.string(node.props, "photo"),
                photos: [context.string(node.props, "photo2"), context.string(node.props, "photo3"), context.string(node.props, "photo4")].compactMap { $0 },
                more: context.string(node.props, "more"),
                video: context.bool(node.props, "video"),
                file: context.string(node.props, "file"),
                fileInfo: context.string(node.props, "fileInfo"),
                fileType: context.string(node.props, "fileType"),
                highlight: context.bool(node.props, "highlight"),
                highlightWord: context.string(node.props, "highlightWord"),
                deleted: context.bool(node.props, "deleted"),
                edited: context.bool(node.props, "edited"),
                failed: context.bool(node.props, "failed"),
                link: context.bool(node.props, "link"),
                action: context.string(node.props, "action"),
                sticker: context.string(node.props, "sticker"),
                quoteName: context.string(node.props, "quoteName"),
                quoteText: context.string(node.props, "quoteText"),
                quoteImage: context.string(node.props, "quoteImage"),
                reactions: node.slots["reactions"] ?? [],
                context: context,
                path: node.id,
                events: node.events
            )
        case "Reaction":
            KCReaction(
                emoji: context.string(node.props, "emoji") ?? "",
                count: context.string(node.props, "count") ?? "",
                mine: context.bool(node.props, "mine"),
                onCard: context.bool(node.props, "onCard")
            )
        case "NotificationCard":
            KCNotificationCard(
                type: context.string(node.props, "type") ?? "thread",
                image: context.string(node.props, "image"),
                label: context.string(node.props, "label"),
                place: context.string(node.props, "place") ?? "",
                time: context.string(node.props, "time") ?? "",
                title: context.string(node.props, "title") ?? "",
                message: context.string(node.props, "message"),
                count: context.string(node.props, "count"),
                unread: context.bool(node.props, "unread"),
                seeAll: context.string(node.props, "seeAll"),
                image2: context.string(node.props, "image2"),
                placeImage: context.string(node.props, "placeImage"),
                actions: node.slots["actions"] ?? [],
                mentions: node.slots["mentions"] ?? [],
                reactions: node.slots["reactions"] ?? [],
                context: context,
                path: node.id,
                events: node.events
            )
        case "SubNotification":
            KCSubNotification(
                sender: context.string(node.props, "sender") ?? "",
                time: context.string(node.props, "time") ?? "",
                message: context.string(node.props, "message") ?? "",
                unread: context.bool(node.props, "unread")
            )
        case "TabBar":
            KCTabBar(
                tabs: [context.string(node.props, "tab1") ?? "", context.string(node.props, "tab2") ?? ""],
                selected: Int(context.string(node.props, "selected") ?? "1") ?? 1,
                badge2: context.string(node.props, "badge2"),
                events: node.events
            )
        case "Input":
            KCSearchInput(placeholder: context.string(node.props, "placeholder") ?? "Search", value: context.string(node.props, "value"))
        case "ButtonCall":
            KCButtonCall(type: context.string(node.props, "type") ?? "call", label: context.string(node.props, "label"), active: context.bool(node.props, "active"))
        case "ChatAvatars":
            KCChatAvatars(
                type: context.string(node.props, "type") ?? "icon",
                icon: context.string(node.props, "icon"),
                image: context.string(node.props, "image"),
                unread: context.bool(node.props, "unread"),
                active: context.bool(node.props, "active")
            )
        case "CardFeed":
            KCCardFeed(
                author: context.string(node.props, "author") ?? "",
                time: context.string(node.props, "time") ?? "",
                text: context.string(node.props, "text") ?? "",
                avatar: context.string(node.props, "avatar"),
                image: context.string(node.props, "image"),
                stacked: context.bool(node.props, "stacked")
            )
        case "CardGathering":
            KCCardGathering(
                day: context.string(node.props, "day") ?? "",
                date: context.string(node.props, "date") ?? "",
                title: context.string(node.props, "title") ?? "",
                place: context.string(node.props, "place") ?? "",
                trophy: context.bool(node.props, "trophy")
            )
        case "InputVerification":
            KCInputVerification(
                count: Int(context.string(node.props, "count") ?? "6") ?? 6,
                value: context.string(node.props, "value") ?? "",
                error: context.bool(node.props, "error")
            )
        case "InputPin":
            KCInputPin(count: Int(context.string(node.props, "count") ?? "6") ?? 6, filled: Int(context.string(node.props, "filled") ?? "0") ?? 0)
        case "PinPad":
            KCPinPad(events: node.events)
        case "EmptyState":
            KCEmptyState(image: context.string(node.props, "image") ?? "illustration/empty-chat",
                         title: context.string(node.props, "title") ?? "",
                         message: context.string(node.props, "message"),
                         messageWidth: resolveLength(node.props["messageWidth"]))
        case "EmojiBar":
            KCEmojiBar(emojis: (context.string(node.props, "emojis") ?? "😄 😐 🤓 👌 👹").split(separator: " ").map(String.init), events: node.events)
        case "ContextMenu":
            KCContextMenu(items: node.slots["items"] ?? [], context: context, path: node.id,
                          width: resolveLength(node.props["width"]) > 0 ? resolveLength(node.props["width"]) : 200)
        case "MenuItem":
            KCMenuItem(icon: context.string(node.props, "icon") ?? "", label: context.string(node.props, "label") ?? "",
                       critical: context.bool(node.props, "critical"), separated: context.bool(node.props, "separated"),
                       iconColor: context.string(node.props, "iconColor"))
        case "Modal" where context.string(node.props, "label") != nil:
            KCSheet(
                label: context.string(node.props, "label") ?? "",
                icon: context.string(node.props, "icon"),
                content: node.slots["content"] ?? [],
                buttons: node.slots["buttons"] ?? [],
                closeEvent: node.events["close"],
                context: context,
                path: node.id
            )
        case "Modal":
            KCModal(title: context.string(node.props, "title") ?? "", message: context.string(node.props, "message"),
                    image: context.string(node.props, "image"),
                    stacked: context.string(node.props, "actions") == "vertical",
                    buttons: node.slots["buttons"] ?? [], context: context, path: node.id)
        case "ProfileAction":
            KCProfileAction(icon: context.string(node.props, "icon") ?? "ic-line-call", label: context.string(node.props, "label") ?? "")
        case "Tag":
            KCTag(label: context.string(node.props, "label") ?? "", selected: context.bool(node.props, "selected"),
                  outlined: context.bool(node.props, "outlined"), icon: context.string(node.props, "icon"),
                  filled: context.bool(node.props, "filled"))
        case "JumpButton":
            KCJumpButton(count: context.string(node.props, "count"), event: node.events["tap"])
        case "TextField":
            KCTextField(
                placeholder: context.string(node.props, "placeholder") ?? "",
                value: context.string(node.props, "value"),
                event: node.events["field"]
            )
        case "RepliesLine":
            KCRepliesLine(
                type: context.string(node.props, "type") ?? "replies",
                label: context.string(node.props, "label") ?? "Replies",
                images: [context.string(node.props, "image"), context.string(node.props, "image2"), context.string(node.props, "image3")].compactMap { $0 },
                event: node.events["tap"]
            )
        case "SnackBar":
            KCSnackBar(
                title: context.string(node.props, "title") ?? "",
                message: context.string(node.props, "message"),
                image: context.string(node.props, "image"),
                event: node.events["tap"]
            )
        case "ThreadItem":
            KCThreadItem(
                title: context.string(node.props, "title") ?? "",
                preview: context.string(node.props, "preview"),
                image: context.string(node.props, "image"),
                replies: context.string(node.props, "replies"),
                time: context.string(node.props, "time")
            )
        case "GatheringPost":
            KCGatheringPost(
                type: context.string(node.props, "type") ?? "game",
                sport: context.string(node.props, "sport"),
                sportIcon: context.string(node.props, "sportIcon") ?? "ic-line-tennis-ball",
                level: context.string(node.props, "level"),
                title: context.string(node.props, "title") ?? "",
                date: context.string(node.props, "date") ?? "",
                format: context.string(node.props, "format"),
                place: context.string(node.props, "place") ?? "",
                replies: context.string(node.props, "replies"),
                time: context.string(node.props, "time"),
                spots: context.string(node.props, "spots"),
                image: context.string(node.props, "image"),
                tournament: context.string(node.props, "tournament")
            )
        case "Timestamp":
            KCTimestamp(text: context.string(node.props, "text") ?? "")
        case "SystemMessage":
            KCSystemMessage(
                icon: context.string(node.props, "icon"),
                text: context.string(node.props, "text") ?? "",
                action: context.string(node.props, "action"),
                event: node.events["action"]
            )
        case "ChatBar":
            KCChatBar(placeholder: context.string(node.props, "placeholder") ?? "Message",
                      open: context.bool(node.props, "open"), focus: context.bool(node.props, "focus"),
                      replyName: context.string(node.props, "replyName"), replyText: context.string(node.props, "replyText"),
                      replyIcon: context.string(node.props, "replyIcon"),
                      type: context.string(node.props, "type") ?? "default", value: context.string(node.props, "value"),
                      events: node.events)
        case "Toggle":
            KCToggle(on: context.bool(node.props, "value"), disabled: context.bool(node.props, "disabled"), event: node.events["change"])
        case "CallTopBar":
            KCCallTopBar(type: context.string(node.props, "type") ?? "voice", name: context.string(node.props, "name") ?? "",
                         status: context.string(node.props, "status") ?? "Calling...", muted: context.bool(node.props, "muted"),
                         live: context.bool(node.props, "live"),
                         events: node.events)
        case "TopNavPin":
            KCTopNavPin(type: context.string(node.props, "type") ?? "text", text: context.string(node.props, "text") ?? "",
                        fileType: context.string(node.props, "fileType") ?? "pdf", count: Int(context.string(node.props, "count") ?? "1") ?? 1,
                        position: Int(context.string(node.props, "position") ?? "1") ?? 1, events: node.events)
        case "MessageStatus":
            KCMessageStatus(type: context.string(node.props, "type") ?? "sent",
                            images: [context.string(node.props, "image"), context.string(node.props, "image2"), context.string(node.props, "image3")].compactMap { $0 },
                            more: context.string(node.props, "more"), event: node.events["retry"])
        case "Sheet":
            KCBottomSheet(top: context.string(node.props, "top") ?? "handle", title: context.string(node.props, "title") ?? "",
                    image: context.string(node.props, "image"), height: context.number(node.props, "height").map { CGFloat($0) },
                    content: node.slots["content"] ?? [], context: context, path: node.id)
        case "Hint":
            KCHint(state: context.string(node.props, "state") ?? "normal", text: context.string(node.props, "text") ?? "",
                   icon: context.bool(node.props, "icon", default: true))
        case "Badge":
            KCBadge(type: context.string(node.props, "type") ?? "number", size: context.string(node.props, "size") ?? "XS",
                    tone: context.string(node.props, "tone") ?? "brand", fill: context.string(node.props, "fill") ?? "subtle",
                    square: context.string(node.props, "shape") == "square", text: context.string(node.props, "text") ?? "")
        case "Checkbox":
            KCCheckControl(round: context.bool(node.props, "circle"), radio: false, checked: context.bool(node.props, "checked"),
                           disabled: context.bool(node.props, "disabled"), size: context.string(node.props, "size") == "16" ? 16 : 20,
                           event: node.events["change"])
        case "Radio":
            KCCheckControl(round: true, radio: true, checked: context.bool(node.props, "checked"),
                           disabled: context.bool(node.props, "disabled"), size: context.string(node.props, "size") == "16" ? 16 : 20,
                           event: node.events["change"])
        case "VerifiedBadge":
            IconView(name: "icc-badge-verified", size: CGFloat(context.number(node.props, "size") ?? 24))
        case "Tabs":
            KCTabs(tabs: (context.string(node.props, "tabs") ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                   selected: Int(context.string(node.props, "selected") ?? "1") ?? 1, events: node.events)
        case "Tooltip":
            KCTooltip(arrow: context.string(node.props, "arrow") ?? "up-left", light: context.string(node.props, "style") == "light",
                      text: context.string(node.props, "text") ?? "", close: context.bool(node.props, "close"),
                      action: context.string(node.props, "action"), events: node.events)
        case "Skeleton":
            KCSkeleton(type: context.string(node.props, "type") ?? "text", lines: Int(context.string(node.props, "lines") ?? "2") ?? 2,
                       width: context.number(node.props, "width").map { CGFloat($0) }, size: context.string(node.props, "size") ?? "small")
        case "LabeledField":
            KCLabeledField(label: context.string(node.props, "label") ?? "", placeholder: context.string(node.props, "placeholder") ?? "",
                           value: context.string(node.props, "value"), counter: context.string(node.props, "counter"),
                           state: context.string(node.props, "state") ?? "default", strong: context.bool(node.props, "strong"), event: node.events["field"])
        case "VideoControls":
            KCVideoControls(playing: context.bool(node.props, "playing", default: true), progress: context.number(node.props, "progress") ?? 0.55,
                            muted: context.bool(node.props, "muted"), events: node.events)
        case "StandardNavigation":
            KCStandardNavigation(title: context.string(node.props, "title") ?? "",
                                 icons: (context.string(node.props, "icons") ?? "ic-line-search, ic-line-user, ic-line-settings-02").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                                 events: node.events)
        case "InviteRow":
            KCInviteRow(name: context.string(node.props, "name") ?? "", message: context.string(node.props, "message") ?? "",
                        image: context.string(node.props, "image"), image2: context.string(node.props, "image2"),
                        square: context.bool(node.props, "square"), place: context.string(node.props, "place"),
                        placeImage: context.string(node.props, "placeImage"), chip: context.string(node.props, "chip"),
                        action: context.string(node.props, "action"), respond: context.bool(node.props, "respond"),
                        unread: context.bool(node.props, "unread"), events: node.events)
        case "CommunityCard":
            KCCommunityCard(size: context.string(node.props, "size") ?? "sm", name: context.string(node.props, "name") ?? "",
                            image: context.string(node.props, "image"), members: context.string(node.props, "members"),
                            level: context.string(node.props, "level"), icon: context.string(node.props, "icon"),
                            tag: context.string(node.props, "tag"), about: context.string(node.props, "about"),
                            gatherings: context.string(node.props, "gatherings"), friends: context.string(node.props, "friends"),
                            friendImages: [context.string(node.props, "friend"), context.string(node.props, "friend2"), context.string(node.props, "friend3")].compactMap { $0 },
                            verified: context.bool(node.props, "verified"), event: node.events["tap"])
        case "SearchBox":
            KCSearchBox(placeholder: context.string(node.props, "placeholder") ?? "Find a community", value: context.string(node.props, "value"),
                        focus: context.bool(node.props, "focus"), subject: context.string(node.props, "subject"),
                        subjectIcon: context.string(node.props, "subjectIcon") ?? "ic-solid-component", back: context.bool(node.props, "back", default: true),
                        events: node.events)
        case "DateElement":
            KCLine(text: context.string(node.props, "text") ?? "", style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                .padding(.horizontal, 8)
                .frame(height: 30)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.secondary")))
                .modifier(TapEmit(event: node.events["tap"]))
        case "BottomDock":
            KCBottomDock(primary: context.string(node.props, "primary") ?? "Continue", secondary: context.string(node.props, "secondary"),
                         horizontal: context.string(node.props, "orientation") == "horizontal", hint: context.string(node.props, "hint"),
                         disabled: context.bool(node.props, "disabled"), events: node.events)
        case "ProgressBar":
            KCProgressBar(style: context.string(node.props, "style") ?? "brand", value: context.number(node.props, "value"),
                          width: context.number(node.props, "width").map { CGFloat($0) } ?? 350)
        case "FloatingField":
            KCFloatingField(label: context.string(node.props, "label") ?? "", value: context.string(node.props, "value"),
                            focus: context.bool(node.props, "focus"), event: node.events["field"])
        case "CheckRow":
            KCCheckRow(label: context.string(node.props, "label") ?? "", checked: context.bool(node.props, "checked"),
                       divider: context.bool(node.props, "divider", default: true), event: node.events["change"])
        case "Stepper":
            KCStepper(value: context.string(node.props, "value") ?? "0", focus: context.bool(node.props, "focus"), events: node.events)
        case "TimeTabs":
            KCTimeTabs(start: context.string(node.props, "start") ?? "", end: context.string(node.props, "end") ?? "",
                       selected: context.string(node.props, "selected") ?? "end", events: node.events)
        case "TagIcon":
            KCTagIcon(label: context.string(node.props, "label") ?? "", icon: context.string(node.props, "icon") ?? "ic-cat-generic",
                      active: context.bool(node.props, "active"), event: node.events["tap"])
        case "CommunityAvatar":
            KCPicture(name: "community/" + (context.string(node.props, "category") ?? "general"))
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .modifier(TapEmit(event: node.events["tap"]))
        case "NameField":
            KCNameField(placeholder: context.string(node.props, "placeholder") ?? "Add a community name", value: context.string(node.props, "value"),
                        focus: context.bool(node.props, "focus"), event: node.events["field"])
        case "DayChip":
            KCDayChip(label: context.string(node.props, "label") ?? "", state: context.string(node.props, "state") ?? "default", event: node.events["tap"])
        case "SetupCard":
            KCSetupCard(step: context.string(node.props, "step") ?? "Step 1 of 3:", title: context.string(node.props, "title") ?? "",
                        message: context.string(node.props, "message") ?? "", action: context.string(node.props, "action") ?? "Try out",
                        progress: context.number(node.props, "progress") ?? 0.25, events: node.events)
        case "AnnouncementCard":
            KCAnnouncementCard(type: context.string(node.props, "type") ?? "post", image: context.string(node.props, "image"),
                               text: context.string(node.props, "text") ?? "", time: context.string(node.props, "time") ?? "",
                               views: context.string(node.props, "views"), likes: context.string(node.props, "likes"),
                               reactions: node.slots["reactions"] ?? [], context: context, path: node.id, events: node.events)
        case "PipCall":
            KCPipCall(image: context.string(node.props, "image"), video: context.bool(node.props, "video"), event: node.events["tap"])
        default:
            UnknownComponent(name: node.use)
        }
    }
}

/// Two soft black shadows, as on the bars' buttons and pills (Figma: drop shadows at 5%).
private extension View {
    func kcSoftShadow(_ large: CGFloat, _ small: CGFloat) -> some View {
        self
            .shadow(color: Color.black.opacity(0.05), radius: large / 2)
            .shadow(color: Color.black.opacity(0.05), radius: small / 2)
    }
}

/// top-nav, Type Chats Tab, Subtype Center Title. Measured on the KChat Homepage (47991:86328),
/// 2026-12-09: 106 high in all, a fade from the base surface at the top to clear at the bottom
/// behind the status bar and the bar; the bar is 56 high from y 50, 16 at the sides: the user's
/// avatar (48, round, 1.5 white edge outside) on the left, the title in subheading-m semibold in
/// the middle, and a 44 round white button with a 20 icon on the right.
///
/// Type Default, Subtype Default (chat info, 42467:455674): 56 high in the page flow, a 44 round
/// button with the 20 back arrow at 16 from the left, nothing else.
struct KCTopNav: View {
    let type: String
    let title: String
    let image: String?
    let trailIcon: String
    let subtitle: String?
    let rightIcon: String?
    let leadIcon: String?
    /// search: the typed text (empty or left out: just the caret).
    var value: String? = nil
    let leadEvent: String?
    let trailEvent: String?
    let events: [String: String]

    var body: some View {
        switch type {
        case "default": backBar
        case "group", "direct": groupBar
        case "call": callBar
        case "topic": topicBar
        case "thread": threadBar
        case "search": searchBar
        default: chatsTab
        }
    }

    /// Type Group, Subtype Default (group chat 48838:1362497): 118 high in all, the chat
    /// background behind the status bar (50), then 6, the 56 bar, 6, over a fade to clear. 8 at the
    /// sides: a 44 round back button (brand arrow); a white pill (4 inside, 20 on the right) with
    /// the 36 group picture, the name in body-m semibold and the subtitle in caption-s regular
    /// tertiary; on the right a white 90 x 44 pill with two 44 buttons (threads, call), 2 apart.
    private var groupBar: some View {
        VStack(spacing: 0) {
            KChatMobile.color("sem.surface.base-chat").frame(height: 50)
            HStack(spacing: 8) {
                KCNavButton(icon: "ic-line-arrow-left", event: leadEvent)
                HStack(spacing: type == "direct" ? 12 : 8) {
                    KCAvatarImage(name: image, size: 36)
                        .overlay(alignment: .bottomTrailing) {
                            // Type Direct: the person's 14 online badge (success, a 3 white edge).
                            if type == "direct" {
                                Circle().fill(KChatMobile.color("sem.icon.success"))
                                    .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 3))
                                    .frame(width: 14, height: 14)
                                    .offset(x: 4, y: 4)
                            }
                        }
                    VStack(alignment: .leading, spacing: 0) {
                        KCLine(text: title, style: TextStyles.bodyM, weight: .semibold, color: "sem.text.primary")
                        if let subtitle, !subtitle.isEmpty {
                            KCLine(text: subtitle, style: TextStyles.captionS, weight: .regular, color: "sem.text.tertiary")
                        }
                    }
                }
                .padding(.leading, 4)
                .padding(.trailing, 20)
                .frame(height: 44)
                .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
                .modifier(TapEmit(event: events["tapTitle"]))
                .layoutPriority(-1)
                Spacer(minLength: 0)
                HStack(spacing: 2) {
                    if type == "direct" {
                        KCNavButton(icon: "ic-line-video", event: events["tapVideo"], shadow: false)
                    } else {
                        KCNavButton(icon: "ic-line-chat-bubbles", event: events["tapThreads"], shadow: false)
                    }
                    KCNavButton(icon: "ic-line-call", event: events["tapCall"], shadow: false)
                }
                .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(16, 8))
            }
            .padding(.horizontal, 8)
            .frame(height: 56)
            .padding(.vertical, 6)
            .background(
                LinearGradient(colors: [KChatMobile.color("sem.surface.base-chat"), KChatMobile.color("sem.surface.base-chat").opacity(0)], startPoint: .top, endPoint: .bottom)
                    .allowsHitTesting(false)
            )
        }
        .frame(width: KChatMobile.screenWidth, height: 118, alignment: .top)
    }

    /// Type Thread, Subtype Default (thread 52097:102396): laid out as the group bar (118 in all,
    /// the chat background behind the status bar, a fade to clear). The 44 round back button and a
    /// white pill (8 on the left, 16 on the right, soft shadows): a 24 chat-bubbles icon, 12, then
    /// "Thread" in body-m semibold primary, "from" in body-s regular tertiary and the place in
    /// body-m semibold sem.text.link. Event tapTitle on the pill.
    private var threadBar: some View {
        VStack(spacing: 0) {
            KChatMobile.color("sem.surface.base-chat").frame(height: 50)
            HStack(spacing: 8) {
                KCNavButton(icon: "ic-line-arrow-left", event: leadEvent)
                HStack(spacing: 12) {
                    IconView(name: "ic-solid-chat-bubbles", size: 24).foregroundStyle(KChatMobile.color("sem.icon.primary"))
                    (Text("Thread ").font(.token(TextStyles.bodyM.family, size: TextStyles.bodyM.size).weight(.semibold))
                        .foregroundColor(KChatMobile.color("sem.text.primary"))
                     + Text("from ").font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                        .foregroundColor(KChatMobile.color("sem.text.tertiary"))
                     + Text(title).font(.token(TextStyles.bodyM.family, size: TextStyles.bodyM.size).weight(.semibold))
                        .foregroundColor(KChatMobile.color("sem.text.link")))
                        .lineLimit(1)
                }
                .padding(.leading, 8)
                .padding(.trailing, 16)
                .frame(height: 44)
                .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
                .modifier(TapEmit(event: events["tapTitle"]))
                .layoutPriority(-1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(height: 56)
            .padding(.vertical, 6)
            .background(
                LinearGradient(colors: [KChatMobile.color("sem.surface.base-chat"), KChatMobile.color("sem.surface.base-chat").opacity(0)], startPoint: .top, endPoint: .bottom)
                    .allowsHitTesting(false)
            )
        }
        .frame(width: KChatMobile.screenWidth, height: 118, alignment: .top)
    }

    /// Type Call Video, Subtype Center Title (calling screen 39474:104637): 112 high from the very
    /// top over a fade from black at 90% to clear; the bar is 56 from y 56, 12 at the sides: a 44
    /// round button in comp.nav.fill-ist (dark at 70%) with a white chevron-down, the title in
    /// body-s semibold white after a 14 lock, and a 44 button with the camera-rotate icon and a
    /// 0.5 white 15% edge. Events tapLead (minimise) and tapTrail (switch camera).
    private var callBar: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: 56)
            HStack(spacing: 0) {
                callButton("ic-line-chevron-down", edge: false).modifier(TapEmit(event: leadEvent))
                Spacer(minLength: 0)
                HStack(spacing: 2) {
                    IconView(name: "ic-line-lock-close", size: 14).foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                    KCLine(text: title, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary-ist")
                }
                Spacer(minLength: 0)
                callButton(trailIcon == "ic-line-edit-square" ? "ic-line-camera-rotate" : trailIcon, edge: true).modifier(TapEmit(event: trailEvent))
            }
            .padding(.horizontal, 12)
            .frame(height: 56)
        }
        .frame(width: KChatMobile.screenWidth, height: 112, alignment: .top)
        .background(LinearGradient(colors: [Color.black.opacity(0.9), Color.black.opacity(0)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false))
    }

    private func callButton(_ icon: String, edge: Bool) -> some View {
        IconView(name: icon, size: 24)
            .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
            .frame(width: 44, height: 44)
            .background(Circle().fill(KChatMobile.color("comp.nav.fill-ist")))
            .overlay(Circle().strokeBorder(Color.white.opacity(edge ? 0.15 : 0), lineWidth: 0.5))
    }

    /// Type Thread List (Topic, 16665:117894): 56 high, 8 at the sides; the back button, the chat's
    /// name in body-l semibold, a 16 divider (sem.border.bolder), a 20 chat-bubble icon, "Topic" in
    /// body-m semibold and the count in caption-m semibold on a 24 grey tile (radius 8); a search
    /// button on the right. title: the chat; subtitle: the count.
    private var topicBar: some View {
        HStack(spacing: 8) {
            IconView(name: "ic-line-arrow-left", size: 20)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(width: 44, height: 44)
                .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                .kcSoftShadow(6, 2)
                .modifier(TapEmit(event: leadEvent))
            HStack(spacing: 0) {
                KCLine(text: title, style: TextStyles.bodyL, weight: .semibold, color: "sem.text.primary")
                Rectangle().fill(KChatMobile.color("sem.border.bolder")).frame(width: 1, height: 16).padding(.horizontal, 8)
                HStack(spacing: 4) {
                    IconView(name: "ic-solid-chat-bubble-alt2", size: 20).foregroundStyle(KChatMobile.color("sem.icon.primary"))
                    KCLine(text: "Topic", style: TextStyles.bodyM, weight: .semibold, color: "sem.text.primary")
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size).weight(.semibold))
                            .foregroundStyle(KChatMobile.color("sem.text.primary"))
                            .frame(minWidth: 24, minHeight: 24)
                            .background(RoundedRectangle(cornerRadius: 8).fill(KChatMobile.color("sem.surface.secondary")))
                    }
                }
            }
            Spacer(minLength: 0)
            IconView(name: rightIcon ?? "ic-line-search", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(width: 44, height: 44)
                .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                .modifier(TapEmit(event: trailEvent))
        }
        .padding(.horizontal, 8)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
        .background(KChatMobile.color("sem.surface.primary"))
    }

    /// Type Search Focus (Universal search, 39074:221020), 2026-12-10: 56 high, 16 at the sides,
    /// 8 between the 44 back button and the field. The field: 40 high, fully round,
    /// sem.surface.alpha-bold (black at 5%; Figma shows the token's own alpha), 12 in on the left and 8 on the right; a 20 brand search icon,
    /// 8, the typed text in body-s regular primary followed by a 1 x 24 brand caret; a 20 clear icon
    /// (secondary, at 80%) in a 24 box on the right. Events tapLead, clear.
    private var searchBar: some View {
        HStack(spacing: 8) {
            IconView(name: "ic-line-arrow-left", size: 20)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(width: 44, height: 44)
                .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                .kcSoftShadow(6, 2)
                .modifier(TapEmit(event: leadEvent))
            HStack(spacing: 8) {
                IconView(name: "ic-line-search", size: 20).foregroundStyle(KChatMobile.color("sem.icon.brand"))
                HStack(spacing: 0) {
                    if let value, !value.isEmpty {
                        KCLine(text: value, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
                    }
                    Rectangle().fill(KChatMobile.color("sem.icon.brand")).frame(width: 1, height: 24)
                }
                Spacer(minLength: 0)
                IconView(name: "ic-solid-x-mark-circle", size: 20)
                    .foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                    .frame(width: 24, height: 24)
                    .opacity(0.8)
                    .modifier(TapEmit(event: events["clear"]))
            }
            .padding(.leading, 12)
            .padding(.trailing, 8)
            .frame(height: 40)
            .frame(maxWidth: .infinity)
            .background(Capsule().fill(KChatMobile.color("sem.surface.alpha-bold")))
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
    }

    private var backBar: some View {
        HStack(spacing: 8) {
            // leadIcon: ic-line-x-mark where the page closes instead of going back (Account Switch).
            IconView(name: leadIcon ?? "ic-line-arrow-left", size: 20)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(width: 44, height: 44)
                .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                .kcSoftShadow(6, 2)
                .modifier(TapEmit(event: leadEvent))
            // Invite people (13022:82924): the title beside the button in subheading-m semibold (20).

            if !title.isEmpty {
                KCLine(text: title, style: TextStyles.subheadingM, weight: .semibold, color: "sem.text.primary")
            }
            Spacer(minLength: 0)
            // New message (12156:94108): a 44 white button on the right (Trail).
            if let rightIcon, !rightIcon.isEmpty {
                IconView(name: rightIcon, size: 20)
                    .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                    .kcSoftShadow(6, 2)
                    .modifier(TapEmit(event: trailEvent))
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
    }

    private var chatsTab: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [KChatMobile.color("sem.surface.base"), KChatMobile.color("sem.surface.base").opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 106)
                .allowsHitTesting(false)
            ZStack {
                Text(title)
                    .font(.token(TextStyles.subheadingM.family, size: TextStyles.subheadingM.size).weight(.semibold))
                    .tracking(TextStyles.subheadingM.tracking)
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .lineLimit(1)
                    .frame(width: 200, height: 28)
                    .kcSoftShadow(12, 6)
                HStack(spacing: 0) {
                    KCAvatarImage(name: image, size: 48)
                        .overlay(Circle().stroke(KChatMobile.color("sem.border.outer-primary"), lineWidth: 1.5).padding(-0.75))
                        .modifier(TapEmit(event: leadEvent))
                    Spacer(minLength: 0)
                    IconView(name: trailIcon, size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                        .kcSoftShadow(6, 2)
                        .modifier(TapEmit(event: trailEvent))
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 56)
            .padding(.top, 50)
        }
        // A screen-wide bar: it sits in an over layer, which gives its children their own size.
        .frame(width: KChatMobile.screenWidth, height: 106, alignment: .top)
    }
}

/// A round picture from the product's images.
private struct KCAvatarImage: View {
    let name: String?
    let size: CGFloat
    var body: some View {
        KCPicture(name: name).frame(width: size, height: size).clipShape(Circle())
    }
}

/// bottom-navigation (older "[KChat] Design System" library). Measured on the KChat Homepage,
/// 2026-12-09: 82 high, fading from clear at the top to white at the bottom; a white pill 361 x
/// 56 (16 from the sides, 2 inside, soft shadows) with four 89.3 wide items: a 30 icon and a
/// hint-m semibold label. The active item has a pale brand fill and the brand colour. The last
/// item is the user's 24 avatar with a white 2 edge and an optional red dot. Figma draws the
/// active icon with a brand gradient; it is drawn in the active colour here.
struct KCBottomNavigation: View {
    let active: String
    let image: String?
    let activitiesCount: String?
    let youDot: Bool
    let events: [String: String]

    private let tabs: [(id: String, label: String, icon: String?)] = [
        ("activities", "Activities", "nav/activities"),
        ("communities", "Communities", "nav/communities"),
        ("chats", "Chats", "nav/chats"),
        ("you", "You", nil),
    ]

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [KChatMobile.color("sem.surface.primary").opacity(0), KChatMobile.color("sem.surface.primary")], startPoint: .top, endPoint: .bottom)
                .allowsHitTesting(false)
            HStack(spacing: 0) {
                ForEach(tabs, id: \.id) { tab in item(tab) }
            }
            .padding(2)
            .background(Capsule().fill(KChatMobile.color("sem.surface.primary")))
            .kcSoftShadow(12, 6)
            .padding(.horizontal, 16)
        }
        .frame(width: KChatMobile.screenWidth, height: 82, alignment: .top)
    }

    private func item(_ tab: (id: String, label: String, icon: String?)) -> some View {
        let on = tab.id == active
        let color = KChatMobile.color(on ? "comp.nav.item-active" : "comp.nav.item")
        return VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let icon = tab.icon {
                    IconView(name: icon, size: 30).foregroundStyle(color)
                } else {
                    KCAvatarImage(name: image, size: 24)
                        .overlay(Circle().stroke(KChatMobile.color("sem.border.outer-cont-secondary"), lineWidth: 2).padding(-1))
                        .kcSoftShadow(6, 2)
                        .frame(width: 30, height: 30)
                        .overlay(alignment: .topTrailing) {
                            if youDot {
                                Circle().fill(KChatMobile.color("sem.surface.critical-alt"))
                                    .frame(width: 8, height: 8)
                                    .overlay(Circle().stroke(KChatMobile.color("sem.border.white"), lineWidth: 2).padding(-1))
                                    .offset(x: -3, y: 3)
                            }
                        }
                }
            }
            .frame(width: 30, height: 30)
            .overlay(alignment: .topLeading) {
                if tab.id == "activities", let count = activitiesCount, !count.isEmpty {
                    // Figma: a critical number badge placed over the tab, its left edge 21.5
                    // right of the icon's, 4 above it.
                    KCBadge(type: "number", size: "XS", tone: "critical", fill: "solid", square: false, text: count)
                        .offset(x: 21.4, y: -4)
                }
            }
            Text(tab.label)
                .font(.token(TextStyles.hintM.family, size: TextStyles.hintM.size).weight(.semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .frame(height: 14)
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(Capsule().fill(on ? KChatMobile.color("comp.nav.fill-active") : Color.clear))
        .contentShape(Capsule())
        .modifier(TapEmit(event: events["tap" + tab.id.prefix(1).uppercased() + tab.id.dropFirst()]))
    }
}

/// One line of text that is cut with "..." at the end when it does not fit.
private struct KCLine: View {
    let text: String
    let style: TokenTextStyle
    let weight: Font.Weight
    let color: String

    var body: some View {
        Text(text)
            .font(.token(style.family, size: style.size).weight(weight))
            .tracking(style.tracking)
            .foregroundStyle(KChatMobile.color(color))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(height: style.lineHeight ?? style.size * 1.3)
    }
}

/// list-chat, Type single, group and community, Unread true and false. Measured on the KChat
/// home page (47991:86328), 2026-12-09: 76 high (12 above and below), the avatar in a 52 white
/// ring, 12 between avatar and text (8 for community), name and time on a 22 line, 2 apart from
/// the message line. Unread: name body-s semibold, message body-s medium, time caption-s medium
/// in the primary text colour, with a dark count badge. Read: name body-s medium, message
/// body-s regular, time caption-s regular in the tertiary colour.
struct KCListChat: View {
    let type: String
    let unread: Bool
    let name: String
    let time: String
    let message: String
    let sender: String?
    let messageIcon: String?
    let pinned: Bool
    let muted: Bool
    let count: String?
    let images: [String?]
    /// The -action types (Forward message, 30524:222190): a round checkbox at the end instead of
    /// the time and count; the message line may name a place in brand ("From [[General]]").
    var selectable: Bool = false
    var checked: Bool = false
    /// community-general: the icon in the brand circle (Figma: the announcement megaphone or the
    /// group icon); the small badge always shows the group icon.
    var avatarIcon: String? = nil
    /// similar-result (Search result, 39074:221044): a third line "View 3 matching results" in
    /// caption-m medium brand with a 16 brand chevron-right (26 high, 4 above and below); the
    /// avatar is the 40 grid (44 with its ring) at the top. Event more.
    var more: String? = nil
    /// Pressed (Homepage, Case 2, 35871:55851): a sem.surface.secondary band behind the row, 68
    /// high, running to the screen's edges (16 past the list's inset on each side).
    var pressed: Bool = false
    var events: [String: String] = [:]

    var body: some View {
        if type != "text-only", let more, !more.isEmpty {
            HStack(alignment: .top, spacing: 12) {
                KCRing { KCGroupAvatar(images: images) }
                    .scaleEffect(44.0 / 52.0)
                    .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 0) {
                    row.padding(.vertical, -12)
                    HStack(spacing: 4) {
                        KCLine(text: more, style: TextStyles.captionM, weight: .medium, color: "sem.text.brand").fixedSize()
                        IconView(name: "ic-line-chevron-right", size: 16).foregroundStyle(KChatMobile.color("sem.icon.brand"))
                    }
                    .frame(height: 26)
                    .modifier(TapEmit(event: events["more"]))
                }
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        } else {
            plainBody
                .background {
                    if pressed {
                        KChatMobile.color("sem.surface.secondary")
                            .padding(.vertical, 4)
                            .padding(.horizontal, -16)
                    }
                }
        }
    }

    /// The text column of a row with no avatar, for similar-result.
    private var row: some View {
        KCListChat(type: "text-only", unread: unread, name: name, time: time, message: message, sender: sender,
                   messageIcon: messageIcon, pinned: pinned, muted: muted, count: count, images: images)
    }

    @ViewBuilder private var plainBody: some View {
        let community = type == "announcement" || type == "general" || type == "community-general"
        HStack(alignment: .center, spacing: type == "community" ? 8 : 12) {
            if type != "text-only" { avatar.frame(width: 52, height: 52) }
            if type == "not-joined" {
                // group-community-not-joined (Communities chat 50412:485156): the name and, under
                // it, the member count in caption-m regular secondary at 80%; no time.
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    KCLine(text: message, style: TextStyles.captionM, weight: .regular, color: "sem.text.secondary")
                        .opacity(0.8)
                        .frame(height: 20)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 12) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: unread ? .semibold : .medium, color: "sem.text.primary")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 4) {
                        // Figma: the secondary icon colour at 30% opacity, set on the instance.
                        if pinned { icon("ic-solid-pin", color: "sem.icon.secondary").opacity(0.3) }
                        if muted { icon("ic-solid-volume-slash-alt", color: "sem.icon.secondary").opacity(0.3) }
                        if !selectable {
                        KCLine(text: time, style: TextStyles.captionS, weight: unread ? .medium : .regular,
                               color: unread || community ? "sem.text.primary" : "sem.text.tertiary")
                            .opacity(community && !unread ? 0.6 : 1)
                            .fixedSize()
                        }
                    }
                }
                .frame(height: 22)
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        // Figma: the tertiary icon colour at 70% opacity, set on the instance.
                        // A rich message (search results): the sender first, then the icon.
                        if message.contains("[["), let sender, !sender.isEmpty {
                            KCLine(text: sender.trimmingCharacters(in: .whitespaces), style: TextStyles.bodyS, weight: .regular, color: "sem.text.secondary").fixedSize()
                        }
                        if let messageIcon, !messageIcon.isEmpty { icon(messageIcon, color: "sem.icon.tertiary").opacity(0.7) }
                        // Community rows (announcement, general): primary when unread, secondary
                        // otherwise, both at 80%.
                        if message.contains("[[") {
                            richText(message, style: TextStyles.bodyS, boldColor: nil, linkColor: KChatMobile.color("sem.text.brand"))
                                .font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                                .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                                .lineLimit(1)
                        } else {
                        KCLine(text: (sender ?? "") + message, style: TextStyles.bodyS, weight: unread ? .medium : .regular,
                               color: community && unread ? "sem.text.primary" : "sem.text.secondary")
                            .opacity(community ? 0.8 : 1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let count, !count.isEmpty { KCBadge(type: "number", size: "XS", tone: "gray", fill: "solid", square: false, text: count) }
                }
                .frame(height: 20)
            }
            }
            if selectable {
                KCCheckControl(round: true, radio: false, checked: checked, disabled: false, size: 20, event: nil).modifier(TapEmit(event: events["toggle"]))
            }
        }
        .padding(.vertical, type == "announcement" ? 8 : 12)
        .padding(.horizontal, (type == "announcement" || type == "general") && !selectable ? 12 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func icon(_ name: String, color: String) -> some View {
        IconView(name: name, size: 16).foregroundStyle(KChatMobile.color(color))
    }

    @ViewBuilder private var avatar: some View {
        switch type {
        case "community": KCCommunityAvatar(image: images[0])
        case "announcement":
            // A 48 brand square (radius 12) with the white megaphone; a 20 brand badge with the
            // same icon on its bottom-right (white 1.5 edge).
            KCRoleAvatar(icon: "ic-solid-announcement-02", square: true)
        case "general":
            KCRoleAvatar(icon: "ic-solid-user-group-alt", square: false)
        case "community-general":
            KCRoleAvatar(icon: avatarIcon ?? "ic-solid-user-group-alt", square: false, badge: "ic-solid-user-group-alt")
        case "group", "not-joined": KCRing { KCGroupAvatar(images: images) }
        default: KCRing { KCPicture(name: images[0]).frame(width: 48, height: 48).clipShape(Circle()) }
        }
    }
}

/// The 2 pt white ring round a 48 avatar (avatar-wrap).
private struct KCRing<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        content()
            .padding(2)
            .background(Circle().fill(KChatMobile.color("sem.surface.primary")))
    }
}

/// A picture from the product's images folder, filling its frame; grey when it is missing.
private struct KCPicture: View {
    let name: String?
    @Environment(\.productFolder) private var productFolder
    var body: some View {
        #if canImport(UIKit)
        if let loaded = loadProductImage(name, in: productFolder) {
            Image(uiImage: loaded).resizable().scaledToFill()
        } else {
            KChatMobile.color("sem.surface.tertiary")
        }
        #else
        KChatMobile.color("sem.surface.tertiary")
        #endif
    }
}

/// avatarGroup, Type grid, Size 48: three pictures in a circle, one on the left half and two
/// stacked on the right, with a white gap of about 1.2 between them.
private struct KCGroupAvatar: View {
    let images: [String?]
    var body: some View {
        ZStack(alignment: .topLeading) {
            KChatMobile.color("sem.surface.primary")
            KCPicture(name: images[0]).frame(width: 23.6, height: 48).clipped()
            KCPicture(name: images.count > 1 ? images[1] : nil).frame(width: 23.2, height: 23.4).clipped().offset(x: 24.8, y: 0)
            KCPicture(name: images.count > 2 ? images[2] : nil).frame(width: 23.2, height: 23.4).clipped().offset(x: 24.8, y: 24.6)
        }
        .frame(width: 48, height: 48)
        .clipShape(Circle())
    }
}

/// The community avatar: a square picture (radius 12, white 1 pt edge) on two tilted cards,
/// with a small brand-coloured badge holding the group icon at the bottom right.
private struct KCCommunityAvatar: View {
    let image: String?
    var body: some View {
        ZStack(alignment: .topLeading) {
            card(width: 42.7, height: 41.8, fill: "sem.surface.active")
                .rotationEffect(.degrees(-11))
                .position(x: 16.25, y: 28.34)
            card(width: 45.3, height: 45.3, fill: "sem.surface.tertiary")
                .rotationEffect(.degrees(-5))
                .position(x: 21.13, y: 26.89)
            KCPicture(name: image)
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
                .position(x: 26, y: 26)
            IconView(name: "ic-solid-user-group-alt", size: 14)
                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                .frame(width: 20, height: 20)
                .background(Circle().fill(KChatMobile.color("sem.surface.brand")))
                .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
                .position(x: 42, y: 42)
        }
        .frame(width: 52, height: 52)
    }

    private func card(width: CGFloat, height: CGFloat, fill: String) -> some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(KChatMobile.color(fill))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
            .frame(width: width, height: height)
    }
}



/// button (Mobile Library). Measured on the Invite page, 2026-12-09. Fully round. L 48 high,
/// 16 at the sides, body-s semibold; M 40, 16 at the sides; S 32, 12 at the sides, caption-m
/// semibold. Icon only: a square of the height with a 20 icon (24 for L). Types: Primary (brand
/// fill, white text), Secondary (dark fill, light text), Gray (black at 5%,
/// comp.button.secondary.fill, no shadow, dark text), White (white with a soft shadow, for icons), Ghost (no fill), Critical (pale red fill,
/// red text) and Link (text only: brand and underlined, primary when disabled; red with intent Critical). XL (56) and
/// Secondary-Alt are built too. Not built: XS, Outline, Success, the brand-gradient Primary of
/// the sign-up screens.
struct KCButton: View {
    let type: String
    let size: String
    let intent: String
    let label: String?
    let icon: String?
    let iconOnly: Bool
    let fullWidth: Bool
    let disabled: Bool
    /// A button over the content (Invite's Add): two shadows, 12 blur 8 down and 2, black at 5%.
    var floating: Bool = false
    /// The icon's own colour (Community home: a brand sparkle and a red calendar on Gray S).
    var iconColor: String? = nil
    /// Icon Right (button-animation "1 of 2 ›", Community file): the icon after the label.
    var iconRight: Bool = false

    private var height: CGFloat { size == "XL" ? 56 : size == "L" ? 48 : size == "S" ? 32 : 40 }
    private var side: CGFloat { size == "S" ? 12 : 16 }
    private var iconSize: CGFloat { iconOnly ? (size == "L" ? 24 : 20) : (size == "S" ? 16 : 20) }
    // XL (onboarding's Continue, 52020:90145): 56 high, body-m semibold.
    private var style: TokenTextStyle { size == "S" ? TextStyles.captionM : size == "XL" ? TextStyles.bodyM : TextStyles.bodyS }

    private var contentColor: String {
        switch type {
        case "Primary": return "sem.text.primary-ist"
        case "Secondary": return "sem.text.primary-inv"
        case "Critical": return "sem.text.critical"
        case "Secondary-Alt": return "sem.text.brand"
        // Link: brand and underlined (Event Detail 15755:121410: "Add to calendar"); disabled it
        // is primary at 30% (OTP Verification 52004:80401: "Request a new code in").
        case "Link": return intent == "Critical" ? "sem.text.critical" : (disabled ? "sem.text.primary" : "sem.text.brand")
        default: return intent == "Critical" ? "sem.text.critical" : "sem.text.primary"
        }
    }

    var body: some View {
        let color = KChatMobile.color(contentColor)
        HStack(spacing: size == "S" ? 4 : 8) {
            if !iconRight, let icon, !icon.isEmpty {
                IconView(name: icon, size: iconSize).foregroundStyle(iconColor.map { KChatMobile.color($0) } ?? color)
            }
            if !iconOnly, let label, !label.isEmpty {
                Text(label)
                    .underline(type == "Link" && !disabled)
                    .font(.token(style.family, size: style.size).weight(.semibold))
                    .foregroundStyle(color)
                    .lineLimit(1)
            }
            if iconRight, let icon, !icon.isEmpty {
                IconView(name: icon, size: iconSize).foregroundStyle(iconColor.map { KChatMobile.color($0) } ?? color)
            }
        }
        .padding(.horizontal, iconOnly || type == "Link" ? 0 : side)
        .frame(width: iconOnly ? height : nil, height: height)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        // A button keeps its label whole: in a row it takes its own width, never less.
        .fixedSize(horizontal: !fullWidth, vertical: false)
        .background(background)
        .shadow(color: Color.black.opacity(floating ? 0.05 : 0), radius: 6, x: 0, y: 8)
        .shadow(color: Color.black.opacity(floating ? 0.05 : 0), radius: 1)
        // Disabled: 30% (OTP Verification 52004:80401).
        .opacity(disabled ? 0.3 : 1)
    }

    @ViewBuilder private var background: some View {
        switch type {
        // Primary with intent Critical (Unpin, 44685:211641): comp.button.critical.fill, white text.
        case "Primary" where intent == "Critical": Capsule().fill(KChatMobile.color("comp.button.critical.fill"))
        case "Primary": Capsule().fill(KChatMobile.color("comp.button.primary.fill"))
        case "Secondary": Capsule().fill(KChatMobile.color("sem.surface.primary-inv"))
        case "Critical": Capsule().fill(KChatMobile.color("comp.button.secondary-critical.fill"))
        // Gray, every size (Community home, Link this Device, Waiting, the Unpin dialog):
        // comp.button.secondary.fill (black at 5%), no shadow. (The white button with soft
        // shadows first measured on the Invite page is the White type.)
        case "Gray": Capsule().fill(KChatMobile.color("comp.button.secondary.fill"))
        // Secondary-Alt (Welcome's Log in): pale brand, comp.button.secondary-alt.fill.
        case "Secondary-Alt": Capsule().fill(KChatMobile.color("comp.button.secondary-alt.fill"))
        case "White": Capsule().fill(KChatMobile.color("comp.button.white.fill")).kcSoftShadow(6, 2)
        default: Color.clear
        }
    }
}


/// tag, icon only, no fill: a 16 icon in a 24 (xs, radius 12) or 32 (sm, radius 14) box.
private struct KCIconTag: View {
    let icon: String
    let box: CGFloat
    var body: some View {
        IconView(name: icon, size: 16)
            .foregroundStyle(KChatMobile.color("sem.icon.primary"))
            .frame(width: box, height: box)
            .contentShape(RoundedRectangle(cornerRadius: box == 24 ? 12 : 14))
    }
}

/// list-user, Direction horizontal, Size medium. Measured on the Invite page, 2026-12-09: 68
/// high, the avatar in a 52 white ring (44 ring and 40 avatar for 2-actions), 12 to the text:
/// name body-s medium, the handle caption-m regular in the tertiary colour at 80% opacity, 16
/// to the trailing part. Types: default (an optional label badge such as Admin), selection
/// (a round checkbox), action (a "more" tag) and 2-actions (a Primary S button and a close tag).
/// Direction vertical (picture over name, the chosen strip) is built. Not built: the small direction.
struct KCListUser: View {
    let type: String
    let name: String
    let handle: String?
    let image: String?
    let status: String
    let checked: Bool
    let badge: String?
    let actionLabel: String
    var direction: String = "horizontal"
    var disabled: Bool = false
    /// account: an icon in place of the picture (Add another account).
    var icon: String? = nil
    /// account: a word after the handle ("Logged out").
    var note: String? = nil
    let events: [String: String]

    var body: some View {
        if direction == "vertical" { vertical }
        else if type == "account" { account }
        else if type == "card" { card }
        else { horizontal }
    }

    /// type-content-sheet (Account Switch, Choose an account 52842:327240): 64 high, 12 inside, a
    /// 40 round picture (or an icon in brand on sem.surface.active), 16 to the name in body-s
    /// medium primary over the handle and note in caption-m regular secondary at 70%. Event tap.
    private var account: some View {
        HStack(spacing: 16) {
            Group {
                if let icon, !icon.isEmpty {
                    IconView(name: icon, size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(KChatMobile.color("sem.surface.active")))
                } else {
                    KCPicture(name: image).frame(width: 40, height: 40).clipShape(Circle())
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                KCLine(text: name, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                if let handle, !handle.isEmpty {
                    KCLine(text: handle + ((note ?? "").isEmpty ? "" : " • " + (note ?? "")), style: TextStyles.captionM, weight: .regular, color: "sem.text.secondary")
                        .opacity(0.7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(height: 64)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .modifier(TapEmit(event: events["tap"]))
    }

    /// list-checkbox, Type avatar (Account Switch, Limit Reached 52842:327076): a 64 card, radius
    /// 14, 12 above and below, 16 at the sides: a 32 picture, 12, the name in body-s medium primary
    /// over the handle in caption-m tertiary, and a 20 round checkbox. Checked: sem.surface.active
    /// with a sem.border.brand edge; otherwise sem.surface.primary with sem.border.base. Event toggle.
    private var card: some View {
        HStack(spacing: 4) {
            HStack(spacing: 12) {
                KCPicture(name: image).frame(width: 32, height: 32).clipShape(Circle())
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    if let handle, !handle.isEmpty {
                        KCLine(text: handle, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            KCCheckControl(round: true, radio: false, checked: checked, disabled: false, size: 20, event: nil)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color(checked ? "sem.surface.active" : "sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color(checked ? "sem.border.brand" : "sem.border.base"), lineWidth: 1))
        .contentShape(Rectangle())
        .modifier(TapEmit(event: events["toggle"]))
    }

    /// Direction vertical, Size small (the strip of chosen people on Invite, 13022:82924): a 48
    /// picture over the name in caption-s medium, 8 apart. Selection: a remove badge on the
    /// picture's top-right (status-badge x: a 14 dark circle with a white edge and a 12 cross).
    private var vertical: some View {
        VStack(spacing: 8) {
            KCPicture(name: image).frame(width: 48, height: 48).clipShape(Circle())
                .overlay(alignment: .topTrailing) {
                    if type == "selection" {
                        IconView(name: "ic-line-x-mark", size: 12)
                            .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                            .frame(width: 14, height: 14)
                            .background(Circle().fill(KChatMobile.color("sem.surface.primary-inv")))
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1))
                            .frame(width: 18, height: 18)
                            .offset(x: 2, y: -2)
                            .modifier(TapEmit(event: events["remove"]))
                    }
                }
            KCLine(text: name, style: TextStyles.captionS, weight: .medium, color: "sem.text.primary")
                .fixedSize()
        }
        .frame(minWidth: 48)
    }

    @ViewBuilder private var horizontal: some View {
        let small = type == "2-actions"
        HStack(spacing: 12) {
            KCRing { KCPicture(name: image).frame(width: small ? 40 : 48, height: small ? 40 : 48).clipShape(Circle()) }
                .overlay(alignment: .bottomTrailing) {
                    if status == "online" || status == "offline" {
                        // Figma status-badge: green when online, the quaternary grey when away.
                        Circle().fill(KChatMobile.color(status == "online" ? "sem.icon.success" : "sem.icon.quaternary"))
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 3))
                            .frame(width: 14, height: 14)
                    }
                }
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: name, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    if let handle, !handle.isEmpty {
                        KCLine(text: handle, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary").opacity(0.8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
        }
        .frame(height: 68)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var trailing: some View {
        switch type {
        case "selection":
            KCCheckControl(round: true, radio: false, checked: checked, disabled: false, size: 20, event: nil).compositingGroup().opacity(disabled ? 0.3 : 1).modifier(TapEmit(event: disabled ? nil : events["toggle"]))
        case "action":
            KCIconTag(icon: "ic-line-dots-horizontal", box: 24).modifier(TapEmit(event: events["more"]))
        case "2-actions":
            HStack(spacing: 6) {
                KCButton(type: "Primary", size: "S", intent: "Default", label: actionLabel, icon: nil, iconOnly: false, fullWidth: false, disabled: false)
                    .modifier(TapEmit(event: events["accept"]))
                KCIconTag(icon: "ic-line-x-mark", box: 32).modifier(TapEmit(event: events["dismiss"]))
            }
        default:
            if let badge, !badge.isEmpty {
                Text(badge)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .frame(height: 20)
                    .background(Capsule().fill(KChatMobile.color("sem.surface.secondary")))
                    .fixedSize()
            }
        }
    }
}

/// toggle, Size 24 (Mobile Library). Measured 2026-12-09: 44 x 24, fully round, 2 inside; a 20
/// knob in sem.surface.primary-sta. On: sem.surface.brand, knob right. Off: sem.surface.alpha-bolder
/// (black at 10%), knob left. Disabled: 30% opacity. While a flow is played a tap flips it (the
/// screen file is not changed) and sends the "change" event. Sizes 20, 32 and 48 are not built.
struct KCToggle: View {
    let on: Bool
    var disabled: Bool = false
    var event: String? = nil
    @State private var flipped = false
    @Environment(\.playEmit) private var emit

    var body: some View {
        let on = self.on != flipped
        Circle()
            .fill(KChatMobile.color("sem.surface.primary-sta"))
            .frame(width: 20, height: 20)
            .padding(2)
            .frame(width: 44, height: 24, alignment: on ? .trailing : .leading)
            .background(Capsule().fill(KChatMobile.color(on ? "sem.surface.brand" : "sem.surface.alpha-bolder")))
            .opacity(disabled ? 0.3 : 1)
            .contentShape(Capsule())
            .onTapGesture {
                guard let emit, !disabled else { return }
                withAnimation(.easeOut(duration: 0.15)) { flipped.toggle() }
                if let event { emit(event) }
            }
            // The next state of a flow says where the toggle stands; a flip made by the tap that
            // led there must not be counted on top of it.
            .onChange(of: self.on) { flipped = false }
    }
}

/// custom-navigation, Type title, Icon set true (older library; the only variant the screens
/// use, 242 times). Measured on 42411:626338, 2026-12-09: 393 x 56, 16 at the sides, white
/// (sem.surface.primary); a White M icon-only button (40) on the left, an optional one on the
/// right; the title in body-l semibold and an optional subtitle in caption-m regular tertiary,
/// centred in a 200 x 44 box. Type stacked and the text sets are not built.
struct KCCustomNavigation: View {
    let title: String
    let subtitle: String?
    let leftIcon: String
    let rightIcon: String?
    let events: [String: String]

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                KCLine(text: title, style: TextStyles.bodyL, weight: .semibold, color: "sem.text.primary")
                if let subtitle, !subtitle.isEmpty {
                    KCLine(text: subtitle, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
                }
            }
            .frame(width: 200, height: 44)
            HStack(spacing: 0) {
                KCButton(type: "White", size: "M", intent: "Default", label: nil, icon: leftIcon, iconOnly: true, fullWidth: false, disabled: false)
                    .modifier(TapEmit(event: events["back"]))
                Spacer(minLength: 0)
                if let rightIcon, !rightIcon.isEmpty {
                    KCButton(type: "White", size: "M", intent: "Default", label: nil, icon: rightIcon, iconOnly: true, fullWidth: false, disabled: false)
                        .modifier(TapEmit(event: events["right"]))
                }
            }
        }
        .padding(.horizontal, 16)
        // A screen-wide bar: in an over layer its children get their own size.
        .frame(width: KChatMobile.screenWidth, height: 56)
        .background(KChatMobile.color("sem.surface.primary"))
    }
}

/// item-list (a local component of the KChat Core Mobile file, not the Mobile Library; 1,451
/// uses). Measured on Create Gathering (48838:1358611), 2026-12-09. Rows are white, 12 inside
/// (16 on the right for toggle), 12 between parts. default and toggle: a 24 icon in brand inside
/// a 32 box, the label in body-m regular, an optional value under it in caption-m tertiary (2
/// closer); 56 high, 64 with a value. Trailing: a 24 chevron at 70% (default, when asked) or a
/// toggle. link: a 40 round grey box with a link icon; file: a 40 file badge; both with the label
/// in body-s medium and the value in caption-m. Figma binds link and file to the old token names
/// (surface/surface2, text/heading, text/neutral); the matching sem tokens are used here.
/// Not built: Type10, list + button, toggl-no-icon, no-icon, check-list, the badge.
struct KCItemList: View {
    let type: String
    let label: String
    let value: String?
    let icon: String?
    let chevron: Bool
    let on: Bool
    let fileType: String
    let events: [String: String]
    var iconColor: String = "sem.icon.brand"
    /// list: a full-width row (New message 12156:94108): 16 at the sides and a 1 divider (black
    /// at 10%) from 64 to the right edge.
    var list: Bool = false

    private var small: Bool { type == "link" || type == "file" }

    var body: some View {
        HStack(spacing: 12) {
            lead
            VStack(alignment: .leading, spacing: -2) {
                KCLine(text: label, style: small ? TextStyles.bodyS : TextStyles.bodyM, weight: small ? .medium : .regular, color: "sem.text.primary")
                if let value, !value.isEmpty {
                    KCLine(text: value, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.leading, list ? 16 : 12)
        .padding(.trailing, type == "toggle" || list ? 16 : 12)
        .padding(.vertical, 12)
        .frame(minHeight: 56)
        .frame(maxWidth: .infinity)
        .background(KChatMobile.color("sem.surface.primary"))
        .overlay(alignment: .bottom) {
            if list {
                Rectangle().fill(KChatMobile.color("sem.border.base")).frame(height: 1).padding(.leading, 64)
            }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private var lead: some View {
        switch type {
        case "link":
            IconView(name: icon ?? "ic-line-link-alt", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(width: 40, height: 40)
                .background(Circle().fill(KChatMobile.color("sem.surface.secondary")))
        case "file":
            // Figma: document-type, Type pdf. Drawn as a pale brand badge with the file type.
            Text(fileType)
                .font(.token(TextStyles.captionS.family, size: TextStyles.captionS.size).weight(.semibold))
                .foregroundStyle(KChatMobile.color("sem.text.brand"))
                .frame(width: 40, height: 40)
                .background(RoundedRectangle(cornerRadius: 8).fill(KChatMobile.color("sem.surface.highlight")))
        default:
            if let icon, !icon.isEmpty {
                IconView(name: icon, size: 24)
                    .foregroundStyle(KChatMobile.color(iconColor))
                    .frame(width: 32, height: 32)
            }
        }
    }

    @ViewBuilder private var trailing: some View {
        if type == "toggle" {
            KCToggle(on: on, event: events["change"])
        } else if chevron {
            IconView(name: "ic-line-chevron-right", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                .opacity(0.7)
        }
    }
}

/// field (Mobile Library). Measured on chat info (42467:455674), 2026-12-09: white, 56 high, 12
/// inside and between parts. Lead: a 24 icon in brand inside a 32 box (brand-active for Switch).
/// The label in body-m regular primary. Trail: default, a 24 chevron in sem.icon.secondary;
/// menu, the value in body-s regular tertiary and the chevron, 2 apart; switch, a toggle.
/// plain (Figma Type default, State no-icon): the label only, in a tone: default (primary),
/// brand (Figma binds sem.surface.brand-active to the text) or critical (sem.text.critical).
/// Not built: Date, Input, Input Title, Invalid.
struct KCField: View {
    let type: String
    let label: String
    let icon: String?
    let value: String?
    let on: Bool
    let tone: String
    /// State Filled (Create Gathering, Community file): the icon, the value and the chevron in
    /// primary instead of brand, tertiary and secondary.
    var strong: Bool = false
    /// The label and the value in medium (Create Gathering's Location row).
    var medium: Bool = false
    let events: [String: String]

    private var labelColor: String {
        guard type == "plain" else { return "sem.text.primary" }
        switch tone {
        case "brand": return "sem.surface.brand-active"
        case "critical": return "sem.text.critical"
        default: return "sem.text.primary"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            if type != "plain", let icon, !icon.isEmpty {
                IconView(name: icon, size: 24)
                    .foregroundStyle(KChatMobile.color(strong ? "sem.icon.primary" : (type == "switch" ? "sem.icon.brand-active" : "sem.icon.brand")))
                    .frame(width: 32, height: 32)
            }
            if strong {
                // Figma's filled rows: the value follows the label and takes the room left.
                KCLine(text: label, style: TextStyles.bodyM, weight: medium ? .medium : .regular, color: labelColor)
                    .fixedSize()
                Spacer(minLength: 8)
            } else {
                KCLine(text: label, style: TextStyles.bodyM, weight: medium ? .medium : .regular, color: labelColor)
                    .layoutPriority(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            trailing
        }
        .padding(12)
        .frame(height: 56)
        .frame(maxWidth: .infinity)
        .background(KChatMobile.color("sem.surface.primary"))
        .contentShape(Rectangle())
    }

    @ViewBuilder private var trailing: some View {
        switch type {
        case "switch":
            KCToggle(on: on, event: events["change"])
        case "plain":
            EmptyView()
        default:
            HStack(spacing: 2) {
                if type == "menu", let value, !value.isEmpty {
                    KCLine(text: value, style: TextStyles.bodyS, weight: medium ? .medium : .regular, color: strong ? "sem.text.primary" : "sem.text.tertiary")
                }
                IconView(name: "ic-line-chevron-right", size: 24)
                    .foregroundStyle(KChatMobile.color(strong ? "sem.icon.primary" : "sem.icon.secondary"))
            }
        }
    }
}

/// section-title (Mobile Library). Measured 2026-12-09. default (48838:1360574): 30 high, 2
/// inside, the text in body-s semibold primary. sub (42455:445453): the text in caption-m
/// semibold secondary at 60%, with an optional 20 chevron-down in tertiary, 4 apart.
/// Not built: the filter-head, recent-search and filter-list kinds.
struct KCSectionTitle: View {
    let type: String
    let text: String
    let arrow: Bool
    var centered: Bool = false
    /// The chevron at the far right (Forward message's Recent chats, a collapsible section).
    var spread: Bool = false
    /// An open collapsible section (Communities chat): chevron-up in tertiary at 50%.
    var expanded: Bool = false
    /// heading-section with a Ghost S button on the right (Recent search's "Clear all"):
    /// caption-m semibold primary, 32 high, event tapAction.
    var action: String? = nil
    var actionEvent: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if centered { Spacer(minLength: 0) }
            if type == "header" {
                // list/header (Community home): body-s semibold primary and a 20 chevron-right
                // in tertiary at 50%.
                KCLine(text: text, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary")
                if arrow {
                    IconView(name: "ic-line-chevron-right", size: 20).foregroundStyle(KChatMobile.color("sem.icon.tertiary")).opacity(0.5)
                }
            } else if type == "alphabet" {
                KCLine(text: text, style: TextStyles.captionM, weight: .semibold, color: "sem.text.tertiary")
            } else if type == "sub" {
                KCLine(text: text, style: TextStyles.captionM, weight: .semibold, color: "sem.text.secondary").opacity(0.6)
                if spread { Spacer(minLength: 0) }
                if arrow {
                    IconView(name: expanded ? "ic-line-chevron-up" : "ic-line-chevron-down", size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.tertiary"))
                        .opacity(expanded ? 0.5 : 1)
                }
            } else {
                KCLine(text: text, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary")
            }
            if !(spread && type == "sub") { Spacer(minLength: 0) }
            if let action, !action.isEmpty {
                KCLine(text: action, style: TextStyles.captionM, weight: .semibold, color: "sem.text.primary")
                    .frame(height: 32)
                    .fixedSize()
                    .contentShape(Rectangle())
                    .modifier(TapEmit(event: actionEvent))
            }
        }
        .padding(type == "alphabet" ? 0 : 2)
        .frame(height: type == "alphabet" ? 18 : 30)
        .frame(maxWidth: .infinity)
    }
}

/// nav-button (Mobile Library): a 44 white circle (comp.nav.fill) with a 20 icon in brand and
/// two soft shadows; without the shadow inside a pill that carries its own.
private struct KCNavButton: View {
    let icon: String
    let event: String?
    var shadow: Bool = true
    var body: some View {
        IconView(name: icon, size: 20)
            .foregroundStyle(KChatMobile.color("sem.icon.brand"))
            .frame(width: 44, height: 44)
            .background {
                if shadow {
                    Circle().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2)
                } else {
                    Circle().fill(KChatMobile.color("comp.nav.fill"))
                }
            }
            .modifier(TapEmit(event: event))
    }
}

/// A row that wraps, with its own gaps across and down (Figma: wrap, gap and row gap).
private struct KCFlow: Layout {
    var across: CGFloat
    var down: CGFloat

    private func arrange(_ width: CGFloat, _ subviews: Subviews) -> (CGSize, [CGPoint]) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += line + down
                line = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + across
            widest = max(widest, x - across)
            line = max(line, size.height)
        }
        return (CGSize(width: widest, height: y + line), origins)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal.width ?? .infinity, subviews).0
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let origins = arrange(bounds.width, subviews).1
        for (view, origin) in zip(subviews, origins) {
            view.place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }
}

/// chat-message-bubble, Type Received and Sent, Subtype Default (Mobile Library). Measured on
/// the group chat 48838:1362497, 2026-12-09. A row 12 in from both sides; the bubble at most 276
/// wide, radius 14, a 0.75 border, 2 inside. Received: white (comp.chat.bubble-received) with
/// sem.border.base, 42 kept on the left for the sender's 36 picture (level with the bubble's
/// bottom), the sender's name in caption-s medium comp.chat.username. Sent: comp.chat.bubble-sent
/// with comp.chat.bubble-sent-border, on the right. The text in body-m regular primary, 8 and 6
/// inside; an optional mention before it in comp.chat.mention. The time (hint-m regular primary
/// at 40%, with the read-receipts tick on sent messages) sits in the bottom-right corner; the
/// last line keeps room for it. Reactions (the "reactions" slot) wrap under the text, 2 across
/// and 4 down. The thread line under the bubble: a 16 arrow at 50%, up to three 24 pictures
/// overlapping by 8, the reply count in caption-m medium, a dot and the time in caption-m
/// regular secondary at 50%. Photos, video, files, links, stickers, quoted replies, notices, deleted and edited are built
/// (see the properties). Not built: voice messages, the call record.
struct KCChatMessage: View {
    let type: String
    let sender: String?
    let mention: String?
    let text: String
    let time: String
    let receipt: String
    let image: String?
    let showAvatar: Bool
    /// Off: no room kept for the sender's picture (the lifted message of a context menu).
    let avatarSpace: Bool
    let thread: String?
    let threadTime: String?
    let threadImages: [String?]
    /// A picture sent in the message (1-1 chat, 48109:382366): 276 x 200, radius 12, at the top
    /// of a 280 bubble; the text (the caption) follows under it.
    let photo: String?
    /// photo-chat Number 4+: three more pictures make a 2 x 2 grid of 137 squares, 2 apart; more
    /// ("+8") darkens the last square (black at 40%) with the count in subheading-m medium white.
    var photos: [String] = []
    var more: String? = nil
    /// A video: a 40 dark round play button over the picture (media-loading, Type play).
    var video: Bool = false
    /// A file (attachment, Type file): a white 12-radius box, 4 inside, a 48 tile with the file
    /// type's 36 picture (images/file/file-<fileType>), 8, the name in caption-m medium and the
    /// size and type in caption-s secondary at 50%. With no text the bubble keeps only the time.
    var file: String? = nil
    var fileInfo: String? = nil
    var fileType: String? = nil
    /// Jump to searched text (49501:1295122): the found message gets a 2 sem.border.active ring
    /// (radius 14) and the searched word is drawn in sem.text.brand.
    var highlight: Bool = false
    var highlightWord: String? = nil
    /// Subtype Deleted (Chat Action, Delete): a slim bubble, 10 above and below, 14 at the sides,
    /// a 16 trash in secondary and "Deleted message" in body-s regular primary at 60%.
    var deleted: Bool = false
    /// Edited: "Edited · " before the time.
    var edited: Bool = false
    /// message-status Type error (1-1 chat, 34798:306321): "Not sent. Tap to retry" in caption-s
    /// regular critical under the sent bubble, right-aligned, 24 high. Event retry.
    var failed: Bool = false
    /// A link message (34798:308232): the text in sem.text.link.
    var link: Bool = false
    /// type notice: the action under the notice text ("Update now"), body-s semibold brand.
    var action: String? = nil
    /// Sticker (Chat Action, 48204:710043): no bubble fill; the sender in a white pill, the 131
    /// sticker picture (images/sticker/<name>), and the time in a black 30% pill (hint-m) at the
    /// bottom-right, overlapping the sticker by 8.
    var sticker: String? = nil
    /// reply In Chat Message (Chat Action, 48204:710027): the quoted message at the top of the
    /// bubble, 8 at the sides, 8 above. A 2 brand line (radius 4) beside: the quoted person in
    /// caption-s medium brand, then an optional 20 picture and the quoted text in body-m regular
    /// primary on one line. Event openQuote.
    var quoteName: String? = nil
    var quoteText: String? = nil
    var quoteImage: String? = nil
    let reactions: [ScreenNode]
    let context: RenderContext
    let path: String
    let events: [String: String]

    private var sent: Bool { type == "sent" }
    private var hasPhoto: Bool { !(photo ?? "").isEmpty }

    var body: some View {
        VStack(alignment: sent ? .trailing : .leading, spacing: 6) {
            HStack(alignment: .bottom, spacing: 6) {
                if !sent && avatarSpace {
                    Group {
                        if showAvatar { KCAvatarImage(name: image, size: 36).modifier(TapEmit(event: events["tapSender"])) }
                        else { Color.clear }
                    }
                    .frame(width: 36, height: 36)
                }
                bubble
            }
            if failed {
                KCLine(text: "Not sent. Tap to retry", style: TextStyles.captionS, weight: .regular, color: "sem.text.critical")
                    .frame(height: 24)
                    .modifier(TapEmit(event: events["retry"]))
            }
            if let thread, !thread.isEmpty {
                threadLine.padding(.leading, sent || !avatarSpace ? 0 : 42).modifier(TapEmit(event: events["openThread"]))
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: sent ? .trailing : .leading)
    }

    /// A picture with no text (Jump to newest, 53549:566514): the sender in a white pill above, the
    /// picture (272 x 200, radius 12) in a 2-padded bubble with the time in a dark pill on it, and
    /// the reactions under the bubble.
    private var mediaOnly: Bool { hasPhoto && text.isEmpty && (file ?? "").isEmpty }

    @ViewBuilder private var bubble: some View {
        if type == "notice" { noticeBubble } else if deleted { deletedBubble } else if !(sticker ?? "").isEmpty { stickerBubble } else if mediaOnly { mediaBubble } else { textBubble }
    }

    /// A message this version cannot show (1-1 chat, 34798:303586 and 35224:79738): a white bubble
    /// with a sem.border.base edge, radius 14, 12 above, below and on the left, 16 on the right; a
    /// 16 brand alert-circle in a 24 box, 4, then the text in body-s regular tertiary and an optional
    /// action in body-s semibold brand, 6 apart. At most 288 wide. Event action.
    private var noticeBubble: some View {
        HStack(alignment: .top, spacing: 4) {
            IconView(name: "ic-line-alert-circle", size: 16)
                .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 6) {
                Text(text)
                    .font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                    .foregroundStyle(KChatMobile.color("sem.text.tertiary"))
                    .lineSpacing((TextStyles.bodyS.lineHeight ?? 22) - TextStyles.bodyS.size * 1.2)
                    .fixedSize(horizontal: false, vertical: true)
                if let action, !action.isEmpty {
                    KCLine(text: action, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.brand")
                        .modifier(TapEmit(event: events["action"]))
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.leading, 12)
        .padding(.trailing, 16)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 0.75))
        .modifier(KCMaxWidth(width: 288))
    }

    private var deletedBubble: some View {
        HStack(spacing: 8) {
            // With its own text ("This message can't be displayed", 34798:304228): a brand info icon.
            if text.isEmpty {
                IconView(name: "ic-line-trash", size: 16).foregroundStyle(KChatMobile.color("sem.icon.secondary"))
            } else {
                IconView(name: "ic-line-info-circle", size: 16).foregroundStyle(KChatMobile.color("sem.icon.brand"))
            }
            KCLine(text: text.isEmpty ? "Deleted message" : text, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary").opacity(0.6)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color(sent ? "comp.chat.bubble-sent" : "comp.chat.bubble-received")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color(sent ? "comp.chat.bubble-sent-border" : "sem.border.base"), lineWidth: 0.75))
    }

    private var stickerBubble: some View {
        VStack(alignment: sent ? .trailing : .leading, spacing: 6) {
            if !sent, let sender, !sender.isEmpty {
                KCLine(text: sender, style: TextStyles.captionS, weight: .medium, color: "comp.chat.username")
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Capsule().fill(KChatMobile.color("sem.surface.primary")))
                    .overlay(Capsule().strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 0.75))
            }
            KCPicture(name: "sticker/" + (sticker ?? ""))
                .scaledToFit()
                .frame(width: 131, height: 131)
                .padding(.bottom, 10)
                .overlay(alignment: .bottomTrailing) {
                    HStack(spacing: 2) {
                        Text(time)
                            .font(.token(TextStyles.hintM.family, size: TextStyles.hintM.size))
                            .foregroundStyle(KChatMobile.color("sem.text.primary-ist"))
                        if sent, receipt != "none" {
                            IconView(name: receipt == "seen" ? "ic-line-read-receipts" : "ic-line-check", size: 12)
                                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                        }
                    }
                    .padding(.vertical, 2)
                    .padding(.horizontal, 4)
                    .background(Capsule().fill(Color.black.opacity(0.3)))
                }
                .padding(2)
            if !reactions.isEmpty {
                KCFlow(across: 2, down: 4) {
                    NodeList(nodes: reactions, context: context, path: path + "/reactions")
                }
            }
        }
    }

    private var mediaBubble: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !sent, let sender, !sender.isEmpty {
                KCLine(text: sender, style: TextStyles.captionS, weight: .medium, color: "comp.chat.username")
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Capsule().fill(KChatMobile.color("sem.surface.primary")))
                    .overlay(Capsule().strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 0.75))
                    .padding(.top, 2)
            }
            KCPicture(name: photo)
                .frame(width: 272, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    HStack(spacing: 2) {
                        Text(time)
                            .font(.token(TextStyles.hintM.family, size: TextStyles.hintM.size))
                            .foregroundStyle(KChatMobile.color("sem.text.primary-ist"))
                        if sent, receipt != "none" {
                            IconView(name: receipt == "seen" ? "ic-line-read-receipts" : "ic-line-check", size: 12)
                                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                        }
                    }
                    .padding(.vertical, 2)
                    .padding(.horizontal, 4)
                    .background(Capsule().fill(Color.black.opacity(0.3)))
                    .padding(6)
                }
                .padding(2)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color(sent ? "comp.chat.bubble-sent" : "comp.chat.bubble-received")))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color(sent ? "comp.chat.bubble-sent-border" : "sem.border.base"), lineWidth: 0.75))
                .modifier(TapEmit(event: events["openPhoto"]))
            if !reactions.isEmpty {
                KCFlow(across: 2, down: 4) {
                    NodeList(nodes: reactions, context: context, path: path + "/reactions")
                }
                .frame(width: 276, alignment: .leading)
            }
        }
    }

    @ViewBuilder private var quote: some View {
        if let quoteName, !quoteName.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                RoundedRectangle(cornerRadius: 4).fill(KChatMobile.color("sem.surface.brand")).frame(width: 2)
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: quoteName, style: TextStyles.captionS, weight: .medium, color: "sem.text.brand")
                    HStack(spacing: 4) {
                        if let quoteImage, !quoteImage.isEmpty {
                            KCPicture(name: quoteImage).scaledToFit().frame(width: 20, height: 20)
                        }
                        KCLine(text: quoteText ?? "", style: TextStyles.bodyM, weight: .regular, color: "sem.text.primary")
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            .padding(.horizontal, 8)
            .modifier(TapEmit(event: events["openQuote"]))
        }
    }

    private var textBubble: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !sent, let sender, !sender.isEmpty {
                KCLine(text: sender, style: TextStyles.captionS, weight: .medium, color: "comp.chat.username")
                    .padding(.top, 6)
                    .padding(.horizontal, 8)
            }
            quote
            if hasPhoto {
                Group {
                    if photos.count >= 3 {
                        VStack(spacing: 2) {
                            HStack(spacing: 2) { cell(photo); cell(photos[0]) }
                            HStack(spacing: 2) {
                                cell(photos[1])
                                cell(photos[2]).overlay {
                                    if let more, !more.isEmpty {
                                        ZStack {
                                            Color.black.opacity(0.4)
                                            KCLine(text: more, style: TextStyles.subheadingM, weight: .medium, color: "sem.text.primary-ist")
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        KCPicture(name: photo).frame(width: 276, height: 200)
                    }
                }
                .overlay {
                    if video {
                        IconView(name: "ic-solid-play", size: 18)
                            .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(KChatMobile.color("sem.surface.primary-ist")))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .modifier(TapEmit(event: events["openPhoto"]))
            }
            if let file, !file.isEmpty {
                HStack(spacing: 8) {
                    KCPicture(name: "file/file-" + (fileType ?? "pdf"))
                        .frame(width: 36, height: 36)
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
                    VStack(alignment: .leading, spacing: 0) {
                        KCLine(text: file, style: TextStyles.captionM, weight: .medium, color: "sem.text.primary")
                        if let fileInfo, !fileInfo.isEmpty {
                            KCLine(text: fileInfo, style: TextStyles.captionS, weight: .regular, color: "sem.text.secondary").opacity(0.5)
                        }
                    }
                    .padding(.trailing, 8)
                    .frame(minWidth: 132, maxWidth: text.isEmpty ? nil : .infinity, alignment: .leading)
                }
                .padding(4)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
                .modifier(TapEmit(event: events["openFile"]))
            }
            VStack(alignment: .leading, spacing: 6) {
                if text.isEmpty && !(file ?? "").isEmpty {
                    Color.clear.frame(height: 12)
                } else {
                    messageText
                }
                if !reactions.isEmpty {
                    KCFlow(across: 2, down: 4) {
                        NodeList(nodes: reactions, context: context, path: path + "/reactions")
                    }
                }
            }
            .frame(maxWidth: hasPhoto ? 276 : nil, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.top, sender == nil || sent ? 6 : 4)
            .padding(.bottom, 6)
            .overlay(alignment: .bottomTrailing) {
                timeView.padding(.trailing, 8).padding(.bottom, 6)
            }
        }
        .padding(2)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color(sent ? "comp.chat.bubble-sent" : "comp.chat.bubble-received")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color(sent ? "comp.chat.bubble-sent-border" : "sem.border.base"), lineWidth: 0.75))
        .overlay {
            if highlight {
                RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.border.active"), lineWidth: 2)
            }
        }
        // At most 276 wide, otherwise as wide as the text: the text wraps at 276 and the
        // bubble keeps the height of the wrapped text.
        .modifier(KCMaxWidth(width: hasPhoto ? 280 : 276))
    }

    private func cell(_ name: String?) -> some View {
        KCPicture(name: name).frame(width: 137, height: 137).clipped()
    }

    private var messageText: some View {
        let style = TextStyles.bodyM
        let font = Font.token(style.family, size: style.size)
        let small = Font.token(TextStyles.hintM.family, size: TextStyles.hintM.size)
        var line = Text("")
        if let mention, !mention.isEmpty {
            line = line + Text(mention + " ").foregroundColor(KChatMobile.color("comp.chat.mention"))
        }
        if let word = highlightWord, !word.isEmpty, let range = text.range(of: word) {
            line = line + Text(String(text[..<range.lowerBound])).foregroundColor(KChatMobile.color("sem.text.primary"))
                // On the user's own (sent) bubble the brand would vanish in dark mode, where the
                // bubble itself is brand: the mention colour is brand in light and stays visible in dark.
                + Text(String(text[range])).foregroundColor(KChatMobile.color(sent ? "comp.chat.mention" : "sem.text.brand"))
                + Text(String(text[range.upperBound...])).foregroundColor(KChatMobile.color("sem.text.primary"))
        } else {
            line = line + Text(text).foregroundColor(KChatMobile.color(link ? "sem.text.link" : "sem.text.primary"))
        }
        // Room for the time on the last line (Figma: "Avoidance", 56 received, 72 sent). Not
        // needed when reactions follow: the time then sits beside the last row of reactions.
        if reactions.isEmpty {
            line = line + Text("  ").font(font) + Text((edited ? "Edited · " : "") + time + (sent ? "\u{2003}\u{2002}" : "")).font(small).foregroundColor(.clear)
        }
        // Each line is the style's line height (24 for body-m): the spacing goes between lines,
        // half of it above the first and below the last.
        let gap = (style.lineHeight ?? style.size * 1.5) - style.size * 1.2
        return line
            .font(font)
            .lineSpacing(gap)
            .padding(.vertical, gap / 2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var timeView: some View {
        HStack(spacing: 4) {
            Text(edited ? "Edited · " + time : time)
                .font(.token(TextStyles.hintM.family, size: TextStyles.hintM.size))
                .foregroundStyle(KChatMobile.color("sem.text.primary"))
                .lineLimit(1)
            if sent, receipt != "none" {
                IconView(name: receipt == "seen" ? "ic-line-read-receipts" : "ic-line-check", size: 12)
                    .foregroundStyle(KChatMobile.color("sem.icon.primary"))
            }
        }
        .opacity(0.4)
        .frame(height: 14)
        .fixedSize()
    }

    private var threadLine: some View {
        HStack(spacing: 4) {
            IconView(name: "ic-line-arrow-turn-down-right", size: 16)
                .foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                .opacity(0.5)
            let pictures = threadImages.compactMap { $0 }.filter { !$0.isEmpty }
            if !pictures.isEmpty {
                HStack(spacing: -8) {
                    ForEach(Array(pictures.prefix(3).enumerated()), id: \.offset) { _, name in
                        KCAvatarImage(name: name, size: 24)
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.surface.base-chat"), lineWidth: 1.5))
                    }
                }
            }
            KCLine(text: thread ?? "", style: TextStyles.captionM, weight: .medium, color: "sem.text.primary")
            if let threadTime, !threadTime.isEmpty {
                Circle().fill(KChatMobile.color("sem.icon.secondary")).frame(width: 2, height: 2).opacity(0.5)
                KCLine(text: threadTime, style: TextStyles.captionM, weight: .regular, color: "sem.text.secondary").opacity(0.5)
            }
        }
        .frame(height: 24)
    }
}

/// reaction (Mobile Library): 24 high, fully round, 8 at the sides, a 16 emoji and the count in
/// caption-s medium, 4 apart. Default: sem.surface.alpha-bold fill, primary count. Active (the
/// user's own reaction): no fill, a 1.5 sem.accent.brand.subtle border, the count in
/// comp.chat.bubble-sent-content. The emoji is drawn by the system font, not Figma's pictures.
///
/// onCard (ds-d-chat-bubble reaction-button-s, Type Received, on a notification card): the
/// sem.surface.secondary-d fill with a 1.5 sem.border.base border.
struct KCReaction: View {
    let emoji: String
    let count: String
    let mine: Bool
    var onCard: Bool = false
    var body: some View {
        HStack(spacing: 4) {
            Text(emoji).font(.system(size: 14)).frame(width: 16, height: 16)
            if !count.isEmpty {
                KCLine(text: count, style: TextStyles.captionS, weight: .medium, color: mine ? "comp.chat.bubble-sent-content" : "sem.text.primary")
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 24)
        .background {
            if mine {
                Capsule().strokeBorder(KChatMobile.color("sem.accent.brand.subtle"), lineWidth: 1.5)
            } else if onCard {
                Capsule().fill(KChatMobile.color("sem.surface.secondary-d"))
                    .overlay(Capsule().strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1.5))
            } else {
                Capsule().fill(KChatMobile.color("sem.surface.alpha-bold"))
            }
        }
        .fixedSize()
    }
}

/// timestamp (Mobile Library): a centred line, 4 above and below, 12 at the sides, caption-m
/// regular tertiary. **Bold** parts are drawn medium (Figma: "You" and "3 months" in 12 medium).
struct KCTimestamp: View {
    let text: String
    var body: some View {
        let style = TextStyles.captionM
        Text((try? AttributedString(markdown: text)) ?? AttributedString(text))
            .font(.token(style.family, size: style.size))
            .foregroundStyle(KChatMobile.color("sem.text.tertiary"))
            .multilineTextAlignment(.center)
            .frame(minHeight: style.lineHeight ?? 18)
            .padding(.vertical, 4)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
    }
}

/// system-message (group chat): a centred line, 6 above and below, 12 at the sides: the text in
/// caption-m regular tertiary and an optional action in caption-m semibold brand, 4 apart.
struct KCSystemMessage: View {
    /// Type e2e (1-1 chat): a 12 lock before the text; **words** in the text are drawn heavier.
    var icon: String? = nil
    let text: String
    let action: String?
    let event: String?
    var body: some View {
        HStack(spacing: 4) {
            if let icon, !icon.isEmpty {
                IconView(name: icon, size: 12).foregroundStyle(KChatMobile.color("sem.icon.tertiary"))
            }
            kcRich(text, style: TextStyles.captionM, color: "sem.text.tertiary", strongColor: "sem.text.tertiary")
                .lineLimit(1)
                .frame(height: TextStyles.captionM.lineHeight ?? 18)
            if let action, !action.isEmpty {
                KCLine(text: action, style: TextStyles.captionM, weight: .semibold, color: "sem.text.brand")
                    .modifier(TapEmit(event: event))
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
    }
}

/// chat-bar, Type Default, State default (Mobile Library). Measured 2026-12-09: 84 high in all:
/// a 56 bar (8 inside, 6 between) over a fade from clear to the chat background, then 28 of the
/// chat background for the home indicator. A 40 round white button with the brand plus, a white
/// pill field (40 high, 12 on the left, 4 on the right, soft shadows) with the placeholder in
/// body-m regular secondary at 50% and a 24 brand smile in a 32 box, and a 40 button with the
/// microphone. Place it in an over layer at the bottom. Also built: open (cross), focus (caret, on a
/// keyboard), a typed value with send, a reply bar, and type media (caption).
struct KCChatBar: View {
    let placeholder: String
    /// State action-menu: the attach menu is open, so the plus turns into a close cross.
    var open: Bool = false
    /// State focus: the keyboard is up (no home-indicator band under the bar) and a brand caret
    /// stands before the placeholder.
    var focus: Bool = false
    /// Type Reply: the message being answered sits in the field, over the input line: a 2 brand
    /// bar, the sender in caption-s medium brand, the text in body-m (one line, with an optional
    /// 20 icon such as ic-line-camera), and a 24 cross. The field becomes a 14-radius box.
    var replyName: String? = nil
    var replyText: String? = nil
    var replyIcon: String? = nil
    /// Type Media Sharing (photo preview, 53158:258447): no plus; a 14-radius field with the typed
    /// caption (value, two lines at most, a caret after it) and a 40 round send button in brand.
    var type: String = "default"
    var value: String? = nil
    let events: [String: String]

    private var replying: Bool { !(replyName ?? "").isEmpty }
    private var typed: Bool { type != "media" && !(value ?? "").isEmpty }

    /// State typing (1-1 chat, 34798:307203): the typed text in body-m primary with a brand caret
    /// after it, the smile at the bottom right, and the send button in place of the microphone.
    /// One line: the 40 capsule; longer text: a 12-radius box that grows to 6 lines (6 above and
    /// below, 12 on the left, 6 on the right) and then scrolls.
    private var typedField: some View {
        let style = TextStyles.bodyM
        let long = (value ?? "").count > 28
        return HStack(alignment: .bottom, spacing: 8) {
            (Text(value ?? "").foregroundColor(KChatMobile.color("sem.text.primary"))
             + Text(focus ? "|" : "").foregroundColor(KChatMobile.color("sem.icon.brand")))
                .font(.token(style.family, size: style.size))
                .lineSpacing((style.lineHeight ?? 24) - style.size * 1.2)
                .lineLimit(6)
                .truncationMode(.head)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, long ? 0 : 4)
            IconView(name: "ic-line-smile", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                .frame(width: 32, height: 32)
                .modifier(TapEmit(event: events["emoji"]))
        }
        .padding(.vertical, long ? 6 : 4)
        .padding(.leading, 12)
        .padding(.trailing, long ? 6 : 4)
        .frame(minHeight: 40)
        .background {
            if long {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2)
            } else {
                Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2)
            }
        }
        .modifier(TapEmit(event: events["field"]))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: type == "media" ? .center : .bottom, spacing: 6) {
                if type == "media" {
                    mediaField
                    roundButton("ic-solid-send-alt", events["send"])
                } else {
                    roundButton(open ? "ic-line-x-mark" : "ic-line-plus", events["plus"])
                    if replying { replyField } else if typed { typedField } else { plainField }
                    if typed {
                        roundButton("ic-solid-send-alt", events["send"])
                    } else {
                        roundButton("ic-line-microphone", events["voice"])
                    }
                }
            }
            .padding(8)
            .background(
                LinearGradient(colors: [KChatMobile.color("sem.surface.base-chat").opacity(0), KChatMobile.color("sem.surface.base-chat")], startPoint: .top, endPoint: .bottom)
            )
            if !focus { KChatMobile.color("sem.surface.base-chat").frame(height: 28) }
        }
        .frame(width: KChatMobile.screenWidth)
    }

    private var inputLine: some View {
        HStack(spacing: 8) {
            HStack(spacing: 2) {
                if focus { RoundedRectangle(cornerRadius: 1).fill(KChatMobile.color("sem.icon.brand")).frame(width: 2, height: 24) }
                KCLine(text: placeholder, style: TextStyles.bodyM, weight: .regular, color: "sem.text.secondary")
                    .opacity(0.5)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconView(name: "ic-line-smile", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                .frame(width: 32, height: 32)
                .modifier(TapEmit(event: events["emoji"]))
        }
    }

    @ViewBuilder private var mediaField: some View {
        if (value ?? "").isEmpty && !focus {
            // State default (file preview): a 40 capsule with the placeholder.
            KCLine(text: placeholder, style: TextStyles.bodyM, weight: .regular, color: "sem.text.secondary").opacity(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 12)
                .frame(height: 40)
                .background(Capsule().fill(KChatMobile.color("comp.nav.fill")))
                .modifier(TapEmit(event: events["field"]))
        } else {
            typedMediaField
        }
    }

    private var typedMediaField: some View {
        HStack(alignment: .bottom, spacing: 2) {
            if let value, !value.isEmpty {
                Text(value)
                    .font(.token(TextStyles.bodyM.family, size: TextStyles.bodyM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .lineSpacing((TextStyles.bodyM.lineHeight ?? 24) - TextStyles.bodyM.size * 1.2)
                    .lineLimit(2)
                    .truncationMode(.head)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                KCLine(text: placeholder, style: TextStyles.bodyM, weight: .regular, color: "sem.text.secondary").opacity(0.5)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if focus { RoundedRectangle(cornerRadius: 1).fill(KChatMobile.color("sem.icon.primary")).frame(width: 2, height: 24) }
        }
        .padding(.vertical, 6)
        .padding(.leading, 12)
        .padding(.trailing, 6)
        .frame(minHeight: 60)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("comp.nav.fill")))
        .modifier(TapEmit(event: events["field"]))
    }

    private var plainField: some View {
        inputLine
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .frame(height: 40)
            .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
            .modifier(TapEmit(event: events["field"]))
    }

    private var replyField: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 4).fill(KChatMobile.color("sem.icon.brand")).frame(width: 2, height: 32)
                VStack(alignment: .leading, spacing: 0) {
                    KCLine(text: replyName ?? "", style: TextStyles.captionS, weight: .medium, color: "sem.text.brand")
                    HStack(spacing: 0) {
                        if let replyIcon, !replyIcon.isEmpty {
                            IconView(name: replyIcon, size: 16).foregroundStyle(KChatMobile.color("sem.icon.secondary")).frame(width: 20, height: 20)
                        }
                        KCLine(text: replyText ?? "", style: TextStyles.bodyM, weight: .regular, color: "sem.text.primary")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                IconView(name: "ic-line-x-mark", size: 24)
                    .foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                    .frame(width: 32, height: 32)
                    .modifier(TapEmit(event: events["closeReply"]))
            }
            .frame(height: 48)
            inputLine.frame(height: 32)
        }
        .padding(.top, 6)
        .padding(.bottom, 6)
        .padding(.leading, 12)
        .padding(.trailing, 8)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
        .modifier(TapEmit(event: events["field"]))
    }

    private func roundButton(_ icon: String, _ event: String?) -> some View {
        IconView(name: icon, size: 24)
            .foregroundStyle(KChatMobile.color("sem.icon.brand"))
            .frame(width: 40, height: 40)
            .background(Circle().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
            .modifier(TapEmit(event: event))
    }
}

/// Offers its content at most this width and takes the size the content asks for, so a bubble
/// hugs short text and wraps long text (a frame with a maximum width would always fill it).
private struct KCMaxWidth: ViewModifier {
    let width: CGFloat
    func body(content: Content) -> some View {
        KCMaxWidthLayout(width: width) { content }
    }
}

private struct KCMaxWidthLayout: Layout {
    let width: CGFloat

    private func offer(_ proposal: ProposedViewSize) -> ProposedViewSize {
        ProposedViewSize(width: min(proposal.width ?? width, width), height: nil)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews.first?.sizeThatFits(offer(proposal)) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: offer(proposal))
    }
}

/// Text with **strong** parts (Figma: "@Username" in semibold primary inside secondary text).
private func kcRich(_ text: String, style: TokenTextStyle, color: String, strongColor: String) -> Text {
    var attributed = (try? AttributedString(markdown: text)) ?? AttributedString(text)
    attributed.font = .token(style.family, size: style.size)
    attributed.foregroundColor = KChatMobile.color(color)
    for run in attributed.runs where run.inlinePresentationIntent?.contains(.stronglyEmphasized) == true {
        attributed[run.range].font = Font.token(style.family, size: style.size).weight(.semibold)
        attributed[run.range].foregroundColor = KChatMobile.color(strongColor)
    }
    return Text(attributed)
}

/// Notification Card (a local component of the KChat Core Mobile file, Notification page).
/// Measured on 52097:102226, 2026-12-09. 374 wide, radius 8, 4 above and below; unread cards
/// are sem.surface.active. A 48 picture, 8 in and 12 from the details. First line (16): the
/// type icon (14: a blue chat bubble for Thread, a green @ for Mention, an amber thumb for
/// Reaction), the type in caption-s regular secondary, a 2 dot, the place in caption-s semibold
/// secondary, and the time in 11 regular secondary at 60% on the right. Then the title in body-s
/// medium primary with an optional dark count badge (16), and the message in caption-l regular
/// secondary, two lines at most, **mentions** in semibold primary. Grouped (Grouped Mentions):
/// no message; under it the mentions slot (SubNotification) beside a 2 brand line, and "See all".
/// Reaction: the reactions slot (Reaction, onCard) under the message.
struct KCNotificationCard: View {
    let type: String
    let image: String?
    let label: String?
    let place: String
    let time: String
    let title: String
    let message: String?
    let count: String?
    let unread: Bool
    let seeAll: String?
    /// Invites (group-request): a second picture; the avatar is split in two halves.
    let image2: String?
    /// contact-request: the picture in the From chip (the community or group the person came from).
    let placeImage: String?
    /// Invites: the buttons under the card (Join and Decline, or Cancel), sharing the width.
    let actions: [ScreenNode]
    let mentions: [ScreenNode]
    let reactions: [ScreenNode]
    let context: RenderContext
    let path: String
    let events: [String: String]

    private var grouped: Bool { type == "grouped" }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                if let image2, !image2.isEmpty {
                    HStack(spacing: 2) {
                        KCPicture(name: image).frame(width: 23, height: 48).clipped()
                        KCPicture(name: image2).frame(width: 23, height: 48).clipped()
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                } else {
                    KCAvatarImage(name: image, size: 48)
                }
                VStack(alignment: .leading, spacing: grouped ? 4 : 2) {
                    infoLine
                    if !title.isEmpty {
                    HStack(spacing: 4) {
                        KCLine(text: title, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if let count, !count.isEmpty {
                            Text(count)
                                .font(.token(TextStyles.hintL.family, size: TextStyles.hintL.size).weight(.semibold))
                                .foregroundStyle(KChatMobile.color("sem.text.primary-inv"))
                                .padding(.horizontal, 4)
                                .frame(minWidth: 16, minHeight: 16)
                                .background(Capsule().fill(KChatMobile.color("sem.surface.primary-inv")))
                        }
                    }
                    }
                    if !grouped, let message, !message.isEmpty {
                        kcRich(message, style: TextStyles.captionL, color: "sem.text.secondary", strongColor: "sem.text.primary")
                            .lineLimit(2)
                            .lineSpacing((TextStyles.captionL.lineHeight ?? 20) - TextStyles.captionL.size * 1.2)
                            .padding(.vertical, ((TextStyles.captionL.lineHeight ?? 20) - TextStyles.captionL.size * 1.2) / 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !reactions.isEmpty {
                        KCFlow(across: 2, down: 4) {
                            NodeList(nodes: reactions, context: context, path: path + "/reactions")
                        }
                        .padding(.top, 4)
                    }
                    if !actions.isEmpty {
                        HStack(spacing: 8) {
                            NodeList(nodes: actions, context: context, path: path + "/actions")
                        }
                        .padding(.top, 6)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
            if grouped && !mentions.isEmpty {
                HStack(alignment: .top, spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(KChatMobile.color("sem.surface.brand"))
                        .frame(width: 2)
                        .frame(width: 32)
                    VStack(alignment: .leading, spacing: 4) {
                        NodeList(nodes: mentions, context: context, path: path + "/mentions")
                        if let seeAll, !seeAll.isEmpty {
                            KCLine(text: seeAll, style: TextStyles.captionS, weight: .semibold, color: "sem.text.primary")
                                .padding(.horizontal, 8)
                                .padding(.top, 4)
                                .modifier(TapEmit(event: events["seeAll"]))
                        }
                    }
                }
                .padding(.leading, 16)
            }
        }
        .padding(.top, 4)
        .padding(.bottom, grouped ? 6 : 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8).fill(unread && !grouped ? KChatMobile.color("sem.surface.active") : Color.clear))
        .contentShape(Rectangle())
    }

    @ViewBuilder private var infoLine: some View {
        if type == "contact-request" {
            // Contact request (Unavailable community, 51504:79650): 22 high; after the dot, "From"
            // and a chip (sem.surface.active, fully round, 2 above and below, 4 at the sides) with
            // a 16 picture and the place in caption-s medium brand.
            HStack(spacing: 4) {
                typeIcon.frame(width: 14, height: 14)
                KCLine(text: label ?? defaultLabel, style: TextStyles.captionS, weight: .regular, color: "sem.text.secondary")
                    .fixedSize()
                Circle().fill(KChatMobile.color("sem.icon.tertiary")).frame(width: 2, height: 2)
                KCLine(text: "From", style: TextStyles.captionS, weight: .regular, color: "sem.text.secondary").fixedSize()
                HStack(spacing: 4) {
                    KCAvatarImage(name: placeImage, size: 16)
                    KCLine(text: place, style: TextStyles.captionS, weight: .medium, color: "sem.text.brand")
                }
                .padding(.vertical, 2)
                .padding(.horizontal, 4)
                .background(Capsule().fill(KChatMobile.color("sem.surface.active")))
                .layoutPriority(-1)
                Spacer(minLength: 4)
                Text(time)
                    .font(.token(TextStyles.hintL.family, size: TextStyles.hintL.size))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .opacity(0.6)
                    .fixedSize()
            }
            .frame(height: 22)
        } else {
        HStack(spacing: 4) {
            typeIcon.frame(width: 14, height: 14)
            KCLine(text: label ?? defaultLabel, style: TextStyles.captionS, weight: .regular, color: "sem.text.secondary")
                .fixedSize()
            if !place.isEmpty {
                Circle().fill(KChatMobile.color("sem.icon.tertiary")).frame(width: 2, height: 2)
            }
            KCLine(text: place, style: TextStyles.captionS, weight: .semibold, color: "sem.text.secondary")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(time)
                .font(.token(TextStyles.hintL.family, size: TextStyles.hintL.size))
                .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                .opacity(0.6)
                .fixedSize()
        }
        .frame(height: 16)
        }
    }

    private var defaultLabel: String {
        switch type {
        case "mention": return "Mention"
        case "grouped": return "Mentions"
        case "reaction": return "Reaction"
        case "community-invite": return "Invited to community"
        case "group-invite": return "Invited to group"
        case "contact-request": return "Contact request"
        case "contact-request-sent": return "Contact request sent"
        case "group-request": return "Group request sent"
        default: return "Thread"
        }
    }

    @ViewBuilder private var typeIcon: some View {
        switch type {
        case "mention", "grouped":
            IconView(name: "ic-line-at", size: 10)
                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                .frame(width: 14, height: 14)
                .background(Circle().fill(KChatMobile.color("sem.surface.success-alt")))
        case "reaction":
            IconView(name: "ic-solid-hand-thumb-up", size: 14).foregroundStyle(KChatMobile.color("sem.icon.warning"))
        // Invites: Figma colours these with old palette colours (green 500, pink 500) that have no
        // KChat token; the hex values are used here (drift).
        case "community-invite":
            IconView(name: "ic-solid-user-group-alt", size: 16).foregroundStyle(Color(red: 34.0 / 255, green: 197.0 / 255, blue: 94.0 / 255))
        case "group-invite", "group-request":
            IconView(name: "ic-solid-user-group", size: 16).foregroundStyle(Color(red: 236.0 / 255, green: 72.0 / 255, blue: 153.0 / 255))
        case "contact-request", "contact-request-sent":
            IconView(name: "ic-solid-user", size: 16).foregroundStyle(KChatMobile.color("sem.icon.brand"))
        default:
            IconView(name: "ic-solid-chat-bubble", size: 16).foregroundStyle(KChatMobile.color("sem.icon.info"))
        }
    }
}

/// Sub Notification Card (Group Mention-m, local): one mention inside a grouped card. 4 above
/// and below, 8 at the sides, radius 8, sem.surface.active when unread. The sender in caption-m
/// semibold primary and the time (11, secondary at 60%) on an 18 line; under it the message in
/// caption-l regular secondary, two lines at most, **mentions** in semibold primary.
struct KCSubNotification: View {
    let sender: String
    let time: String
    let message: String
    let unread: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 16) {
                KCLine(text: sender, style: TextStyles.captionM, weight: .semibold, color: "sem.text.primary")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(time)
                    .font(.token(TextStyles.hintL.family, size: TextStyles.hintL.size))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .opacity(0.6)
                    .fixedSize()
            }
            .frame(height: 18)
            kcRich(message, style: TextStyles.captionL, color: "sem.text.secondary", strongColor: "sem.text.primary")
                .lineLimit(2)
                .lineSpacing((TextStyles.captionL.lineHeight ?? 20) - TextStyles.captionL.size * 1.2)
                            .padding(.vertical, ((TextStyles.captionL.lineHeight ?? 20) - TextStyles.captionL.size * 1.2) / 2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 8).fill(unread ? KChatMobile.color("sem.surface.active") : Color.clear))
    }
}

/// Tab bar (Notification header): a sem.surface.active pill, 4 inside, soft shadows, with two
/// 90 x 30 tabs; the selected one is a white pill with soft shadows. Labels in caption-s medium:
/// selected comp.chat.bubble-sent-content, the other secondary. An optional red count after the
/// second label. Events select1 and select2.
struct KCTabBar: View {
    let tabs: [String]
    let selected: Int
    let badge2: String?
    let events: [String: String]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, label in
                let on = index + 1 == selected
                HStack(spacing: 4) {
                    KCLine(text: label, style: TextStyles.captionS, weight: .medium, color: on ? "comp.chat.bubble-sent-content" : "sem.text.secondary")
                    if index == 1, let badge2, !badge2.isEmpty {
                        KCBadge(type: "number", size: "XS", tone: "critical", fill: "solid", square: false, text: badge2)
                    }
                }
                .frame(width: 90, height: 30)
                .background {
                    if on { Capsule().fill(KChatMobile.color("sem.surface.primary")).kcSoftShadow(6, 2) }
                }
                .modifier(TapEmit(event: events["select\(index + 1)"]))
            }
        }
        .padding(4)
        .background(Capsule().fill(KChatMobile.color("sem.surface.active")).kcSoftShadow(6, 2))
        .fixedSize()
    }
}

/// tag, Size sm, type stroke (Mobile Library), as the filter row of the Notification page: 32
/// high, fully round, 12 at the sides. Selected: white with soft shadows, the label in 13
/// semibold brand. Not selected: no fill, 13 medium tertiary.
struct KCTag: View {
    let label: String
    let selected: Bool
    /// outlined (type stroke as on the Topic list, 16665:117894): white, a 1 sem.border.base edge,
    /// radius 14, the label in caption-m medium primary. With an icon and no label: a 32 square
    /// with a 16 icon (sort).
    var outlined: Bool = false
    var icon: String? = nil
    /// filled (tag Size sm, Recent search 39074:221199): sem.surface.secondary, radius 14, 12 at
    /// the sides, the label in caption-m medium primary.
    var filled: Bool = false
    var body: some View {
        Group {
            if let icon, !icon.isEmpty, label.isEmpty {
                IconView(name: icon, size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary")).frame(width: 32, height: 32)
            } else {
                KCLine(text: label, style: TextStyles.captionM, weight: selected ? .semibold : .medium,
                       color: selected ? "sem.text.brand" : (outlined || filled ? "sem.text.primary" : "sem.text.tertiary"))
                    .padding(.horizontal, 12)
                    .frame(height: 32)
            }
        }
        .background {
            if filled {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.secondary"))
            } else if outlined {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary"))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1))
            } else if selected {
                Capsule().fill(KChatMobile.color("sem.surface.primary")).kcSoftShadow(6, 2)
            }
        }
        .fixedSize()
    }
}

/// profile-action (Mobile Library). Measured on chat info (42467:455674), 2026-12-09: white,
/// radius 14, 8 above and below, 12 at the sides, 6 between a 24 brand icon and the label in
/// caption-m regular primary; two soft shadows. In a row of four they share the width equally.
struct KCProfileAction: View {
    let icon: String
    let label: String
    var body: some View {
        VStack(spacing: 6) {
            IconView(name: icon, size: 24).foregroundStyle(KChatMobile.color("sem.icon.brand"))
            KCLine(text: label, style: TextStyles.captionM, weight: .regular, color: "sem.text.primary")
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary")).kcSoftShadow(6, 2))
    }
}

/// input, Type search, State default (Mobile Library). Measured on Invite people
/// (13022:82924), 2026-12-09: 40 high, fully round, sem.surface.alpha-bold (black at 5%), 12 at
/// the sides; a 20 search icon in brand, 8 to the placeholder in body-s regular secondary at 50%
/// (the typed value in primary). Other input types are not built.
struct KCSearchInput: View {
    let placeholder: String
    let value: String?
    var body: some View {
        HStack(spacing: 8) {
            IconView(name: "ic-line-search", size: 20).foregroundStyle(KChatMobile.color("sem.icon.brand"))
            if let value, !value.isEmpty {
                KCLine(text: value, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
            } else {
                KCLine(text: placeholder, style: TextStyles.bodyS, weight: .regular, color: "sem.text.secondary").opacity(0.5)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .frame(height: 40)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(KChatMobile.color("sem.surface.alpha-bold")))
    }
}

/// button-call, Size md (Mobile Library). Measured on the calling screen (39474:104637),
/// 2026-12-09: a 56 circle with a 24 icon; leave: sem.surface.critical-alt (red) with the white
/// call-end; video-mode: sem.surface.primary-ist (dark) with a white video; call:
/// sem.surface.success-alt (green) with the call icon in sem.icon.primary-inv; mute and speaker:
/// dark with a white microphone or speaker (white with a dark icon when active). An optional label
/// under it in caption-m regular sem.text.primary-inv, 4 apart, in an 81 wide column.
/// Not built: the other sizes, the other types.
struct KCButtonCall: View {
    let type: String
    let label: String?
    let active: Bool

    private var look: (fill: String, icon: String, iconColor: String) {
        switch type {
        case "leave": return ("sem.surface.critical-alt", "ic-solid-call-end", "sem.icon.primary-ist")
        case "video-mode": return ("sem.surface.primary-ist", "ic-solid-video", "sem.icon.primary-ist")
        case "mute": return (active ? "sem.surface.primary-sta" : "sem.surface.primary-ist", "ic-solid-microphone", active ? "sem.icon.primary" : "sem.icon.primary-ist")
        case "speaker": return (active ? "sem.surface.primary-sta" : "sem.surface.primary-ist", "ic-solid-volume-high", active ? "sem.icon.primary" : "sem.icon.primary-ist")
        default: return ("sem.surface.success-alt", "ic-solid-call", "sem.icon.primary-inv")
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            IconView(name: look.icon, size: 24)
                .foregroundStyle(KChatMobile.color(look.iconColor))
                .frame(width: 56, height: 56)
                .background(Circle().fill(KChatMobile.color(look.fill)))
            if let label, !label.isEmpty {
                KCLine(text: label, style: TextStyles.captionM, weight: .regular, color: "sem.text.primary-inv")
            }
        }
        .frame(width: label == nil ? 56 : 81)
    }
}

/// The avatar of a community's own chats (list-chat group-community-announcement and -general,
/// Community home 29276:297551): a 48 brand tile (a square with radius 12 for announcements, a
/// circle for groups; Figma: a brand picture and the brand-600 gradient) with a white 24 icon, and
/// a 20 brand badge with a white 1.5 edge and the 14 icon on the bottom-right.
private struct KCRoleAvatar: View {
    let icon: String
    let square: Bool
    var badge: String? = nil
    var body: some View {
        let fill = LinearGradient(colors: [KChatMobile.color("color.brand.600"), KChatMobile.color("sem.surface.brand")], startPoint: .top, endPoint: .bottom)
        ZStack(alignment: .bottomTrailing) {
            Group {
                if square { RoundedRectangle(cornerRadius: 12, style: .continuous).fill(fill) }
                else { Circle().fill(fill) }
            }
            .frame(width: 48, height: 48)
            .overlay(IconView(name: icon, size: 24).foregroundStyle(KChatMobile.color("sem.icon.primary-ist")))
            .frame(width: 52, height: 52)
            IconView(name: badge ?? icon, size: 14)
                .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                .frame(width: 20, height: 20)
                .background(Circle().fill(KChatMobile.color("sem.surface.brand")))
                .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1.5))
                .offset(x: 2, y: 2)
        }
    }
}

/// chat-avatars (older "[KChat] Design System" library), the community switcher of the
/// Communities tab. icon: a 48 white circle with a 24 icon in primary and, when unread, a 14 red
/// dot with a white 2 edge on the top-right. image: the community's picture, 48 with radius 14 and
/// a 1.75 border (sem.border.base), soft shadows; active: a 32 x 4 dark bar under it. action: a
/// white circle with the brand chat-bubble-add.
struct KCChatAvatars: View {
    let type: String
    let icon: String?
    let image: String?
    let unread: Bool
    let active: Bool

    var body: some View {
        switch type {
        case "image":
            KCPicture(name: image)
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1.75))
                .kcSoftShadow(6, 2)
                .overlay(alignment: .bottom) {
                    if active {
                        UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 4)
                            .fill(KChatMobile.color("sem.surface.primary-inv"))
                            .frame(width: 32, height: 4)
                            .offset(y: 11)
                    }
                }
        case "action":
            IconView(name: icon ?? "ic-solid-2t-chat-bubble-add", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                .frame(width: 48, height: 48)
                .background(Circle().fill(KChatMobile.color("sem.surface.primary")).kcSoftShadow(6, 2))
        default:
            // active (Messages, 13186:174731): brand fill, white icon, the dark bar under it.
            IconView(name: icon ?? "ic-solid-chat-bubble", size: 24)
                .foregroundStyle(KChatMobile.color(active ? "sem.icon.primary-ist" : "sem.icon.primary"))
                .frame(width: 48, height: 48)
                .background(Circle().fill(KChatMobile.color(active ? "sem.surface.brand" : "sem.surface.primary")).kcSoftShadow(6, 2))
                .overlay(alignment: .bottom) {
                    if active {
                        UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 4)
                            .fill(KChatMobile.color("sem.surface.primary-inv"))
                            .frame(width: 32, height: 4)
                            .offset(y: 11)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if unread {
                        Circle().fill(KChatMobile.color("sem.surface.critical-alt"))
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 2))
                            .frame(width: 14, height: 14)
                            .offset(x: 0, y: -2)
                    }
                }
        }
    }
}

/// card-feed (Mobile Library), the Social feed card of the Community home: white, radius 12, a
/// 1 sem.border.base edge, 12 inside, 16 between the text and a 64 picture (radius 8). The head:
/// a 24 picture, the author in caption-m semibold and the time in caption-m regular secondary at
/// 75%, 8 apart; under it (6) the post in caption-m regular primary, two lines. stacked: a second
/// card peeks out under it (a 329 x 78 sem.surface.secondary card, radius 14, 16 lower).
struct KCCardFeed: View {
    let author: String
    let time: String
    let text: String
    let avatar: String?
    let image: String?
    let stacked: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    KCPicture(name: avatar).frame(width: 24, height: 24).clipShape(Circle())
                    HStack(spacing: 4) {
                        KCLine(text: author, style: TextStyles.captionM, weight: .semibold, color: "sem.text.primary")
                        KCLine(text: time, style: TextStyles.captionM, weight: .regular, color: "sem.text.secondary").opacity(0.75)
                    }
                }
                Text(text)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .lineLimit(2)
                    .lineSpacing((TextStyles.captionM.lineHeight ?? 18) - TextStyles.captionM.size * 1.2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let image, !image.isEmpty {
                KCPicture(name: image).frame(width: 64, height: 64).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1))
        .background(alignment: .bottom) {
            if stacked {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(KChatMobile.color("sem.surface.secondary"))
                    .padding(.horizontal, 16)
                    .offset(y: 5)
            }
        }
    }
}

/// card-gathering, Type game, Compact (Mobile Library), the Regular schedule card: 220 x 88,
/// white, radius 12, a hairline (black at 7%); 12 inside and between. A 48 x 64 date tile (radius
/// 8, sem.surface.secondary-alt, clipped): the day in caption-m regular on a 24 dark band
/// (sem.surface.primary-inv, text primary-inv) over the date in 20 medium (subheading-m). The
/// title in caption-m semibold, two lines; 4 under it a 12 location icon and the place in
/// caption-m regular secondary. trophy: a 24 grey corner badge (radius 12 top-left) with a trophy.
struct KCCardGathering: View {
    let day: String
    let date: String
    let title: String
    let place: String
    let trophy: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 2) {
                Text(day)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.primary-inv"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 24)
                    .background(KChatMobile.color("sem.surface.primary-inv"))
                Text(date)
                    .font(.token(TextStyles.subheadingM.family, size: TextStyles.subheadingM.size).weight(.medium))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .frame(height: 28)
                Spacer(minLength: 0)
            }
            .frame(width: 48, height: 64)
            .background(KChatMobile.color("sem.surface.secondary-alt"))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 0.5))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size).weight(.semibold))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .lineLimit(2)
                    .lineSpacing((TextStyles.captionM.lineHeight ?? 18) - TextStyles.captionM.size * 1.2)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 4) {
                    IconView(name: "ic-line-location", size: 12).foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                    KCLine(text: place, style: TextStyles.captionM, weight: .regular, color: "sem.text.secondary")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(width: 220, height: 88, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.black.opacity(0.07), lineWidth: 1))
        .overlay(alignment: .bottomTrailing) {
            if trophy {
                IconView(name: "icc-trophy", size: 12)
                    .frame(width: 24, height: 24)
                    .background(UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 0, bottomTrailingRadius: 12, topTrailingRadius: 0).fill(KChatMobile.color("sem.surface.secondary")))
            }
        }
    }
}

/// input-verification, Type 6-items (Mobile Library). Measured on OTP Verification
/// (52004:80401), 2026-12-09: six (or four) 54 boxes, 8 apart, radius 8; the next box to fill is
/// active (a 1.5 sem.border.brand-active edge), the others a 1 sem.border.brand-alt edge. Typed
/// digits in subheading-m semibold primary (guessed: HasValue was not measured). error: the
/// edges in sem.border.critical (guessed).
struct KCInputVerification: View {
    let count: Int
    let value: String
    let error: Bool
    var body: some View {
        let digits = Array(value.prefix(count))
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                let active = index == digits.count && !error
                Text(index < digits.count ? String(digits[index]) : "")
                    .font(.token(TextStyles.subheadingM.family, size: TextStyles.subheadingM.size).weight(.semibold))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    .frame(width: 54, height: 54)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(KChatMobile.color(error ? "sem.border.critical" : (active ? "sem.border.brand-active" : "sem.border.brand-alt")), lineWidth: active ? 1.5 : 1)
                    )
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// input-pin, Type default (Mobile Library). Measured on PIN Creation (52004:80283), 2026-12-09:
/// six 12 circles, 20 apart, 16 at the sides, in a 54 high row, each with a 1 sem.border.brand
/// edge. Filled dots are sem.surface.brand (guessed: only the empty state was measured).
struct KCInputPin: View {
    let count: Int
    let filled: Int
    var body: some View {
        HStack(spacing: 20) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index < filled ? KChatMobile.color("sem.surface.brand") : Color.clear)
                    .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.brand"), lineWidth: 1))
                    .frame(width: 12, height: 12)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .frame(maxWidth: .infinity)
    }
}

/// custom-keyboard, Type Numeric (Mobile Library). Measured on PIN Creation (52004:80283): a 3 x 4
/// grid of 120 x 75 keys (361 wide, no gaps), digits in heading-l (30) medium primary, the last row
/// empty, 0 and a 32 ic-line-delete. While a flow is played a key sends "key" (digits) or "delete".
struct KCPinPad: View {
    let events: [String: String]
    private let rows: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "delete"]]
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<rows.count, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { column in
                        // Fixed key sizes: the pad sits in an over layer, which gives its
                        // children their own size (a flexible width would collapse).
                        key(rows[row][column])
                            .frame(width: 361.0 / 3, height: 75)
                    }
                }
            }
        }
        .frame(width: 361)
    }

    @ViewBuilder private func key(_ label: String) -> some View {
        if label == "delete" {
            IconView(name: "ic-line-delete", size: 32)
                .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .modifier(TapEmit(event: events["delete"]))
        } else if label.isEmpty {
            Color.clear
        } else {
            Text(label)
                .font(.token(TextStyles.headingL.family, size: TextStyles.headingL.size).weight(.medium))
                .foregroundStyle(KChatMobile.color("sem.text.primary"))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .modifier(TapEmit(event: events["key"]))
        }
    }
}

/// empty/… (Mobile Library empty states, style color-accent). Measured on New message
/// (12156:94108) and Messages (13186:174731): a 120 illustration, 16 to the title in 19 bold
/// primary (no text style; body-l bold here), 16 to the message in caption-m regular secondary
/// at 70%, centred, 32 at the sides.
struct KCEmptyState: View {
    let image: String
    let title: String
    let message: String?
    /// The message's width where Figma narrows it (No result found: 259); 0 = the full width.
    var messageWidth: CGFloat = 0
    var body: some View {
        VStack(spacing: 16) {
            KCPicture(name: image).frame(width: 120, height: 120)
            Text(title)
                .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size).weight(.bold))
                .foregroundStyle(KChatMobile.color("sem.text.primary"))
                .multilineTextAlignment(.center)
            if let message, !message.isEmpty {
                Text(message)
                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .opacity(0.7)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: messageWidth > 0 ? messageWidth : .infinity)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
    }
}

/// The quick reactions over a pressed message (Chat Action, 44614:227780): a white pill (6 and 8
/// inside, 8 apart, soft shadows) of 40 cells with 28 emoji, and a last cell in sem.surface.active
/// with the brand chevron-down (more). Emoji are the system's.
struct KCEmojiBar: View {
    let emojis: [String]
    let events: [String: String]
    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(emojis.prefix(5).enumerated()), id: \.offset) { _, emoji in
                Text(emoji).font(.system(size: 26)).frame(width: 40, height: 40).modifier(TapEmit(event: events["react"]))
            }
            IconView(name: "ic-line-chevron-down", size: 24)
                .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                .frame(width: 40, height: 40)
                .background(Circle().fill(KChatMobile.color("sem.surface.active")))
                .modifier(TapEmit(event: events["more"]))
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(Capsule().fill(KChatMobile.color("sem.surface.primary")).kcSoftShadow(6, 2))
        .fixedSize()
    }
}

/// context-menu-chat-bubbles (Mobile Library): 200 wide, radius 14, sem.surface.secondary behind
/// the rows (seen as a thicker line where a row has gapBefore), shadows 12 and 2 at 5%. The rows
/// come from the items slot (MenuItem).
struct KCContextMenu: View {
    let items: [ScreenNode]
    let context: RenderContext
    let path: String
    /// 200 on the message menu; 180 for the attach menu (action-menu).
    var width: CGFloat = 200
    var body: some View {
        VStack(spacing: 0) {
            NodeList(nodes: items, context: context, path: path + "/items")
        }
        .frame(width: width)
        .background(KChatMobile.color("sem.surface.secondary"))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.secondary")).kcSoftShadow(12, 2))
    }
}

/// context-menu-item: 52 high, white (sem.surface.cont), 12 and 16 inside, a 20 icon 16 from the
/// label in body-s regular; critical rows (Delete) in red.
struct KCMenuItem: View {
    let icon: String
    let label: String
    let critical: Bool
    /// The first row of a new section: a 4 band of the menu's grey along its top.
    var separated: Bool = false
    /// The attach menu colours each icon (gallery green, gathering red, photo orange, document blue).
    var iconColor: String? = nil
    var body: some View {
        let color = critical ? "sem.text.critical" : "sem.text.primary"
        HStack(spacing: 16) {
            IconView(name: icon, size: 20).foregroundStyle(KChatMobile.color(iconColor ?? (critical ? "sem.icon.critical" : "sem.icon.primary")))
            KCLine(text: label, style: TextStyles.bodyS, weight: .regular, color: color)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(KChatMobile.color("sem.surface.cont"))
        .overlay(alignment: .top) {
            if separated { KChatMobile.color("sem.surface.secondary").frame(height: 4) }
        }
    }
}

/// modal, Type Default (Mobile Library), with bottom-modal. Measured on Time to update
/// (52004:80049) and Unpin all messages (44685:211641), 2026-12-09: the whole screen under
/// sem.surface.scrim (black at 45%); a 345 white card (radius 14) centred, 24 inside; the title in
/// body-l medium primary, 8 above the message in body-s regular tertiary, both centred; 24 below,
/// the buttons (L) side by side 12 apart (horizontal) or one under the other (vertical). The
/// buttons come from the buttons slot; give them fullWidth.
struct KCModal: View {
    let title: String
    let message: String?
    /// A 77 spot picture above the title (Limit Reached, 52842:327742): it takes 54 of the
    /// layout and hangs over the 24 gap under it, as in Figma.
    var image: String? = nil
    let stacked: Bool
    let buttons: [ScreenNode]
    let context: RenderContext
    let path: String
    var body: some View {
        ZStack {
            KChatMobile.color("sem.surface.scrim").ignoresSafeArea()
            VStack(spacing: 0) {
                if let image, !image.isEmpty {
                    KCPicture(name: image)
                        .frame(width: 77, height: 77)
                        .frame(height: 54, alignment: .top)
                        .offset(y: -1)
                        .padding(.top, 24)
                        .padding(.bottom, 0)
                }
                VStack(spacing: 8) {
                    Text(title)
                        .font(.token(TextStyles.bodyL.family, size: TextStyles.bodyL.size).weight(.medium))
                        .foregroundStyle(KChatMobile.color("sem.text.primary"))
                    if let message, !message.isEmpty {
                        Text(message)
                            .font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                            .foregroundStyle(KChatMobile.color("sem.text.tertiary"))
                            .lineSpacing((TextStyles.bodyS.lineHeight ?? 22) - TextStyles.bodyS.size * 1.2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.top, 24)
                Group {
                    if stacked {
                        VStack(spacing: 12) { NodeList(nodes: buttons, context: context, path: path + "/buttons") }
                    } else {
                        HStack(spacing: 12) { NodeList(nodes: buttons, context: context, path: path + "/buttons") }
                    }
                }
                .padding(24)
            }
            .frame(width: 345)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        }
        // Fills whatever the overlay layer offers: a fixed 852 made the screen taller than the
        // space under the status bar and pushed the page behind it (Invites, 2026-12-09).
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The "4 replies · 2 hours ago" line of threads and gathering posts: a 16 chat bubble and the
/// count in caption-m medium, a 4 dot at 75%, the time in caption-m regular at 70%.
private struct KCReplyMeta: View {
    let replies: String?
    let time: String?
    var color: String = "sem.text.secondary"
    var body: some View {
        HStack(spacing: 8) {
            if let replies, !replies.isEmpty {
                HStack(spacing: 4) {
                    IconView(name: "ic-solid-chat-bubble", size: 16).foregroundStyle(KChatMobile.color(color))
                    KCLine(text: replies, style: TextStyles.captionM, weight: .medium, color: color)
                }
            }
            if let time, !time.isEmpty {
                Circle().fill(KChatMobile.color(color)).frame(width: 4, height: 4).opacity(0.75)
                KCLine(text: time, style: TextStyles.captionM, weight: .regular, color: color).opacity(0.7)
            }
        }
        .frame(height: 28)
    }
}

/// thread-genai-inside, Type full (a local component of the screens file), a thread on the Topic
/// list: white, 12 inside (8 on the right and bottom), a 24 picture and the thread in body-m
/// semibold ("Henry: I'll bring…") on one line; the latest reply in caption-m tertiary (**name:** semibold);
/// then the reply meta.
struct KCThreadItem: View {
    let title: String
    let preview: String?
    let image: String?
    let replies: String?
    let time: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                KCPicture(name: image).frame(width: 24, height: 24).clipShape(Circle())
                // The whole line is semibold in Figma (author and text).
                KCLine(text: title.replacingOccurrences(of: "**", with: ""), style: TextStyles.bodyM, weight: .semibold, color: "sem.text.primary")
            }
            .frame(height: 24)
            if let preview, !preview.isEmpty {
                kcRich(preview, style: TextStyles.captionM, color: "sem.text.tertiary", strongColor: "sem.text.tertiary")
                    .lineLimit(1)
                    .frame(height: 20)
            }
            KCReplyMeta(replies: replies, time: time)
        }
        .padding(.leading, 12)
        .padding(.trailing, 8)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(KChatMobile.color("sem.surface.primary"))
    }
}

/// card-gathering shared in a chat (In? message): full width, radius 12. game: white with shadows
/// (24 at 8%, a hairline at 7%), 12 and 16 inside; the sport icon and name, a dot and the level
/// (crown) in caption-m secondary, a "4/4" badge on the right; the title in body-m semibold on one
/// line; the date, a dot and the format, then the place (12 icons) in caption-m secondary; the reply
/// meta and the organiser's 32 picture. tournament: a dark blue gradient (#25415c to #2f5c94,
/// literal in Figma), white text, the tournament's 20 picture and name on top, metas at 70%.
/// Figma binds the game card to the older token names (text/heading, text/body).
struct KCGatheringPost: View {
    let type: String
    let sport: String?
    let sportIcon: String
    let level: String?
    let title: String
    let date: String
    let format: String?
    let place: String
    let replies: String?
    let time: String?
    let spots: String?
    let image: String?
    let tournament: String?

    private var dark: Bool { type == "tournament" }
    private var meta: String { dark ? "sem.text.primary-ist" : "sem.text.secondary" }

    var body: some View {
        VStack(alignment: .leading, spacing: dark ? 8 : 4) {
            if dark {
                HStack(spacing: 6) {
                    KCPicture(name: image).frame(width: 20, height: 20).clipShape(RoundedRectangle(cornerRadius: 4))
                    KCLine(text: tournament ?? "", style: TextStyles.captionM, weight: .medium, color: "sem.text.primary-ist")
                }
            } else {
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        IconView(name: sportIcon, size: 16).foregroundStyle(KChatMobile.color(meta))
                        KCLine(text: sport ?? "", style: TextStyles.captionM, weight: .regular, color: meta)
                    }
                    if let level, !level.isEmpty {
                        Circle().fill(KChatMobile.color(meta)).frame(width: 3, height: 3)
                        HStack(spacing: 4) {
                            IconView(name: "ic-line-crown", size: 12).foregroundStyle(KChatMobile.color(meta))
                            KCLine(text: level, style: TextStyles.captionM, weight: .regular, color: meta)
                        }
                    }
                    Spacer(minLength: 0)
                    if let spots, !spots.isEmpty {
                        KCLine(text: spots, style: TextStyles.captionM, weight: .medium, color: "sem.text.primary")
                            .padding(.horizontal, 6)
                            .frame(height: 24)
                            .background(Capsule().fill(KChatMobile.color("sem.surface.secondary")))
                    }
                }
                .frame(height: 24)
            }
            KCLine(text: title, style: TextStyles.bodyM, weight: .semibold, color: dark ? "sem.text.primary-ist" : "sem.text.primary")
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    HStack(spacing: 4) {
                        IconView(name: "ic-line-calendar-01", size: 12).foregroundStyle(KChatMobile.color(meta))
                        KCLine(text: date, style: TextStyles.captionM, weight: .regular, color: meta)
                    }
                    if let format, !format.isEmpty {
                        Circle().fill(KChatMobile.color(meta)).frame(width: 3, height: 3)
                        KCLine(text: format, style: TextStyles.captionM, weight: .regular, color: meta)
                    }
                }
                HStack(spacing: 4) {
                    IconView(name: "ic-line-location", size: 12).foregroundStyle(KChatMobile.color(meta))
                    KCLine(text: place, style: TextStyles.captionM, weight: .regular, color: meta)
                }
            }
            .padding(.top, 4)
            .opacity(dark ? 0.7 : 1)
            HStack {
                KCReplyMeta(replies: replies, time: time, color: meta).opacity(dark ? 0.7 : 1)
                Spacer(minLength: 0)
                if !dark, let image, !image.isEmpty {
                    KCPicture(name: image).frame(width: 32, height: 32).clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, dark ? 16 : 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if dark {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 37.0 / 255, green: 65.0 / 255, blue: 92.0 / 255), Color(red: 47.0 / 255, green: 92.0 / 255, blue: 148.0 / 255)], startPoint: .topLeading, endPoint: .bottomTrailing))
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(KChatMobile.color("sem.surface.primary"))
                    .shadow(color: Color.black.opacity(0.08), radius: 12)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.black.opacity(0.07), lineWidth: 1))
            }
        }
    }
}


/// replies-line (thread 52097:102396): a divider row, 12 at the sides and 12 between parts. replies:
/// a 16 arrow-turn-down-right in secondary at 50%, up to three 24 pictures overlapping by 8, then
/// the label in body-s medium primary (34 high). new: a 16 brand arrow-down and the label in
/// body-s medium brand (30 high). A 1 sem.border.base line fills the rest.
struct KCRepliesLine: View {
    let type: String
    let label: String
    let images: [String]
    let event: String?
    var body: some View {
        if type == "more" { moreLine } else { repliesLine }
    }

    /// list/header with a stacked avatarGroup (Search result, 39074:221044): up to three 24
    /// pictures (white 1.5 edge, 8 overlap), 8, the label in caption-m medium brand and a 16 brand
    /// chevron-down. 30 high, no inset. "View more chats & contacts".
    private var moreLine: some View {
        HStack(spacing: 8) {
            if !images.isEmpty {
                HStack(spacing: -8) {
                    ForEach(Array(images.enumerated()), id: \.offset) { _, name in
                        KCAvatarImage(name: name, size: 24)
                            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.white"), lineWidth: 1.5))
                    }
                }
            }
            HStack(spacing: 4) {
                KCLine(text: label, style: TextStyles.captionM, weight: .medium, color: "sem.text.brand").fixedSize()
                IconView(name: "ic-line-chevron-down", size: 16).foregroundStyle(KChatMobile.color("sem.icon.brand"))
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
        .frame(height: 30)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .modifier(TapEmit(event: event))
    }

    private var repliesLine: some View {
        let isNew = type == "new"
        return HStack(spacing: 12) {
            if isNew {
                IconView(name: "ic-line-arrow-down", size: 16).foregroundStyle(KChatMobile.color("sem.icon.brand"))
            } else {
                IconView(name: "ic-line-arrow-turn-down-right", size: 16).foregroundStyle(KChatMobile.color("sem.icon.secondary")).opacity(0.5)
            }
            HStack(spacing: 6) {
                if !isNew && !images.isEmpty {
                    HStack(spacing: -8) {
                        ForEach(Array(images.enumerated()), id: \.offset) { _, name in
                            KCAvatarImage(name: name, size: 24)
                        }
                    }
                }
                KCLine(text: label, style: TextStyles.bodyS, weight: .medium, color: isNew ? "sem.text.brand" : "sem.text.primary")
                    .fixedSize()
            }
            Rectangle().fill(KChatMobile.color("sem.border.base")).frame(height: 1)
        }
        .padding(.horizontal, 12)
        .frame(height: isNew ? 30 : 34)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .modifier(TapEmit(event: event))
    }
}

/// snack-bar, Type media, Style Inverse (Communities chat): 353 x 56, radius 14, dark
/// (sem.surface.primary-inv), 8 on the left and 12 on the right, 8 between parts: a 40 picture
/// (radius 8), the title in body-s semibold and the message in caption-m regular, both
/// primary-inv, and a 20 chevron-right in primary-inv. Two soft shadows (12 at y 8, and 2).
struct KCSnackBar: View {
    let title: String
    let message: String?
    let image: String?
    let event: String?
    var body: some View {
        HStack(spacing: 8) {
            if let image, !image.isEmpty {
                KCPicture(name: image).frame(width: 40, height: 40).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 0) {
                KCLine(text: title, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary-inv")
                if let message, !message.isEmpty {
                    KCLine(text: message, style: TextStyles.captionM, weight: .regular, color: "sem.text.primary-inv")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconView(name: "ic-line-chevron-right", size: 20).foregroundStyle(KChatMobile.color("sem.icon.primary-inv"))
        }
        .padding(.leading, 8)
        .padding(.trailing, 12)
        .frame(width: 353, height: 56)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(KChatMobile.color("sem.surface.primary-inv"))
                .shadow(color: Color.black.opacity(0.05), radius: 6, y: 8)
                .shadow(color: Color.black.opacity(0.05), radius: 1)
        )
        .contentShape(Rectangle())
        .modifier(TapEmit(event: event))
    }
}

/// Modal with a label, Figma "sheet" (Notification, Invites: the Contact Request card, 51515:114941): over the scrim, a 310
/// card, radius 24, fading from the base surface at the top to white. A 56 header (16 at the
/// sides): a white pill (8 inside, soft shadows) with a 16 icon and the label in caption-s medium
/// primary; a 32 white close button with a 20 x-mark on the right. The content slot follows (16 at
/// the sides, 8 apart), then the buttons slot in a row, 20 inside, 12 apart. Event close.
struct KCSheet: View {
    let label: String
    let icon: String?
    let content: [ScreenNode]
    let buttons: [ScreenNode]
    let closeEvent: String?
    let context: RenderContext
    let path: String
    var body: some View {
        ZStack {
            KChatMobile.color("sem.surface.scrim").ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    HStack(spacing: 6) {
                        if let icon, !icon.isEmpty {
                            IconView(name: icon, size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        }
                        KCLine(text: label, style: TextStyles.captionS, weight: .medium, color: "sem.text.primary")
                    }
                    .padding(8)
                    .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
                    Spacer(minLength: 0)
                    IconView(name: "ic-line-x-mark", size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(KChatMobile.color("comp.nav.fill")))
                        .modifier(TapEmit(event: closeEvent))
                }
                .padding(.horizontal, 16)
                .frame(height: 57)
                VStack(spacing: 8) {
                    NodeList(nodes: content, context: context, path: path + "/content")
                }
                .padding(.horizontal, 16)
                HStack(spacing: 12) {
                    NodeList(nodes: buttons, context: context, path: path + "/buttons")
                }
                .padding(20)
            }
            .frame(width: 310)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: [KChatMobile.color("sem.surface.base"), KChatMobile.color("sem.surface.primary")], startPoint: .top, endPoint: .bottom))
            )
        }
        // Fills whatever the overlay layer offers: a fixed 852 made the screen taller than the
        // space under the status bar and pushed the page behind it (Invites, 2026-12-09).
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}


/// field-basic, Type input, State default (Account Switch, Remove Account 52842:327204): 54 high,
/// radius 14, sem.surface.primary with a 1 sem.border.base edge, 12 at the sides. The placeholder
/// in body-s regular secondary at 50%; a value in body-s primary. Event field (tap to type).
struct KCTextField: View {
    let placeholder: String
    let value: String?
    let event: String?
    var body: some View {
        Group {
            if let value, !value.isEmpty {
                KCLine(text: value, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
            } else {
                KCLine(text: placeholder, style: TextStyles.bodyS, weight: .regular, color: "sem.text.secondary").opacity(0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .frame(height: 54)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1))
        .contentShape(Rectangle())
        .modifier(TapEmit(event: event))
    }
}


/// Jump to newest message (53549:569999): a 40 round nav button (comp.nav.fill, soft shadows) with
/// a 20 chevron-down in brand, and the count of new messages in an 18 brand badge (caption-s
/// medium white) centred on its top edge. Place it in an over layer, 12 from the right, just
/// above the chat bar. Event tap.
struct KCJumpButton: View {
    let count: String?
    let event: String?
    var body: some View {
        IconView(name: "ic-line-chevron-down", size: 20)
            .foregroundStyle(KChatMobile.color("sem.icon.brand"))
            .frame(width: 40, height: 40)
            .background(Circle().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
            .overlay(alignment: .top) {
                if let count, !count.isEmpty {
                    Text(count)
                        .font(.token(TextStyles.captionS.family, size: TextStyles.captionS.size).weight(.medium))
                        .foregroundStyle(KChatMobile.color("sem.text.primary-ist"))
                        .padding(.horizontal, 2)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Capsule().fill(KChatMobile.color("sem.surface.brand")))
                        .offset(y: -9)
                }
            }
            .frame(width: 40, height: 40)
            .modifier(TapEmit(event: event))
    }
}

/// top-bar-mixed-calling, Type voice and video (1-1 Chat / 1.1 Default, 38045:95001 and
/// 38066:271363): a call still running while the user is back in a chat. 140 high on
/// sem.surface.primary-ist; the 56 row from y 50: a 40 mute button (white at 30%, a white 24
/// mic-slash) at 12, in the middle a white 24 call or video icon, 6, the name in body-m semibold
/// white, a 3 white dot and the status in caption-m regular sem.text.primary-inv; a 40 red leave
/// button at 341. The chat surface below starts at y 111 with 24 corners: the bar keeps those
/// corners black, so put it after the chat's own top bar in the over layer, and the chat top bar
/// at y 61 (its row then sits at Figma's y 117). Live (connected, 38066:271363): the icon and the
/// dot are sem.surface.success-alt, the name and the call time sem.text.success. Events tapMute,
/// tapLeave, tap (the name).
struct KCCallTopBar: View {
    let type: String
    let name: String
    let status: String
    let muted: Bool
    let live: Bool
    let events: [String: String]

    private func round(_ icon: String, fill: Color, event: String?) -> some View {
        IconView(name: icon, size: 24)
            .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
            .frame(width: 40, height: 40)
            .background(Circle().fill(fill))
            .modifier(TapEmit(event: event))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Path { p in
                p.addRect(CGRect(x: 0, y: 0, width: KChatMobile.screenWidth, height: 140))
                p.addRoundedRect(in: CGRect(x: 0, y: 111, width: KChatMobile.screenWidth, height: 120), cornerSize: CGSize(width: 24, height: 24), style: .continuous)
            }
            .fill(KChatMobile.color("sem.surface.primary-ist"), style: FillStyle(eoFill: true))
            .frame(width: KChatMobile.screenWidth, height: 140)
            .clipped()
            .allowsHitTesting(false)
            HStack(spacing: 0) {
                round(muted ? "ic-solid-microphone" : "ic-solid-mic-slash", fill: Color.white.opacity(0.3), event: events["tapMute"])
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    IconView(name: type == "video" ? "ic-solid-video" : "ic-solid-call", size: 24)
                        .foregroundStyle(KChatMobile.color(live ? "sem.surface.success-alt" : "sem.icon.primary-ist"))
                    KCLine(text: name, style: TextStyles.bodyM, weight: .semibold, color: live ? "sem.text.success" : "sem.text.primary-ist")
                    Circle().fill(KChatMobile.color(live ? "sem.surface.success-alt" : "sem.surface.primary")).frame(width: 3, height: 3)
                    KCLine(text: status, style: TextStyles.captionM, weight: .regular, color: live ? "sem.text.success" : "sem.text.primary-inv")
                }
                .modifier(TapEmit(event: events["tap"]))
                Spacer(minLength: 0)
                round("ic-solid-call-end", fill: KChatMobile.color("sem.surface.critical-alt"), event: events["tapLeave"])
            }
            .padding(.horizontal, 12)
            .frame(height: 56)
            .padding(.top, 50)
        }
        .frame(width: KChatMobile.screenWidth, height: 140, alignment: .top)
    }
}

/// pip-call, InGroup true, size large (Voice call section, 39817:842539; every one of the 281
/// placed instances is this variant): the floating call window over the phone's home screen
/// after the call is minimised. 160 x 187, radius 12, the person's picture filling it under
/// black at 50% with a 32 background blur, their 72 round picture in the middle (on a
/// lavender-to-white fade, soft shadows), and a raised shadow (12 at y 8 and 2, black at 5%).
/// Figma's name tag and talking ring are hidden on the instances read; not drawn. Video (over a
/// chat during a video call, 38066:271692): the person's video only, no blur and no round
/// picture. Event tap.
struct KCPipCall: View {
    let image: String?
    let video: Bool
    let event: String?
    var body: some View {
        ZStack {
            if video {
                KCPicture(name: image).frame(width: 160, height: 187).clipped()
            } else {
                KCPicture(name: image)
                    .frame(width: 160, height: 187)
                    .blur(radius: 16, opaque: true)
                    .clipped()
                Color.black.opacity(0.5)
                KCAvatarImage(name: image, size: 72)
                    .background(Circle().fill(LinearGradient(colors: [Color(red: 0.769, green: 0.71, blue: 0.992), .white], startPoint: .top, endPoint: .bottom)))
                    .shadow(color: .black.opacity(0.05), radius: 6, y: 8)
                    .shadow(color: .black.opacity(0.05), radius: 1)
            }
        }
        .frame(width: 160, height: 187)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 8)
        .shadow(color: .black.opacity(0.05), radius: 1)
        .modifier(TapEmit(event: event))
    }
}

/// top-nav-pin (Chat Action, 1-1 with a pinned message, 44640:270540): the pinned message under
/// the chat's top bar. 393 wide, 2 above and 12 at the sides; a white card (comp.nav.fill)
/// radius 14 with two soft shadows (8 and 4, black at 5%). Inside, 4 above and below, 10 on the
/// left, 8 on the right, 8 apart: the count line (2 wide, 34 high, radius 4; one segment per
/// pinned message, the shown one in sem.surface.primary-inv, the others sem.border.base), then
/// "Pinned Message" in caption-s medium brand over the message in body-s regular primary
/// (`[[@You]]` in brand, as Figma's own mention), and a 24 ghost button with the 20 brand
/// list-pin icon. Types text (50 high), file (a 48 file badge and the file name; 74 high),
/// call-voice and call-video (a 20 outgoing call or video icon and "Voice call" / "Video call"),
/// translation (40 high: "Translate to English" centred in body-s medium brand, a 32 grey
/// round more button on the right). Events tap, tapList (the button), tapMore (translation).
struct KCTopNavPin: View {
    let type: String
    let text: String
    let fileType: String
    let count: Int
    let position: Int
    let events: [String: String]

    private var countLine: some View {
        let n = max(count, 1)
        return VStack(spacing: 2) {
            ForEach(0..<n, id: \.self) { i in
                RoundedRectangle(cornerRadius: 4)
                    .fill(KChatMobile.color(i == min(max(position, 1), n) - 1 ? "sem.surface.primary-inv" : "sem.border.base"))
            }
        }
        .frame(width: 2, height: 34)
    }

    @ViewBuilder private var message: some View {
        switch type {
        case "file":
            HStack(spacing: 2) {
                KCPicture(name: "file/file-" + fileType).frame(width: 48, height: 48)
                KCLine(text: text, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
            }
        case "call-voice", "call-video":
            HStack(spacing: 2) {
                IconView(name: type == "call-video" ? "ic-solid-video-outgoing" : "ic-solid-call-outgoing", size: 20)
                    .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                KCLine(text: text.isEmpty ? (type == "call-video" ? "Video call" : "Voice call") : text, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
            }
        default:
            richText(text, style: TextStyles.bodyS, boldColor: nil, linkColor: KChatMobile.color("sem.text.brand"))
                .font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                .foregroundStyle(KChatMobile.color("sem.text.primary"))
                .lineLimit(1)
                .frame(height: 22)
        }
    }

    private var card: some View {
        Group {
            if type == "translation" {
                ZStack {
                    KCLine(text: text.isEmpty ? "Translate to English" : text, style: TextStyles.bodyS, weight: .medium, color: "sem.text.brand")
                    HStack {
                        Spacer(minLength: 0)
                        IconView(name: "ic-line-dots-horizontal", size: 20)
                            .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(KChatMobile.color("comp.button.secondary.fill")))
                            .modifier(TapEmit(event: events["tapMore"]))
                    }
                    .padding(.trailing, 4)
                }
                .frame(height: 40)
            } else {
                HStack(spacing: 8) {
                    countLine
                    VStack(alignment: .leading, spacing: 2) {
                        KCLine(text: "Pinned Message", style: TextStyles.captionS, weight: .medium, color: "sem.text.brand")
                        message
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    IconView(name: "ic-line-list-pin", size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.brand"))
                        .frame(width: 24, height: 24)
                        .modifier(TapEmit(event: events["tapList"]))
                }
                .padding(.leading, 10)
                .padding(.trailing, 8)
                .padding(.vertical, 4)
                .frame(height: type == "file" ? 74 : 50)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: type == "translation" ? 20 : 14, style: .continuous)
                .fill(KChatMobile.color("comp.nav.fill"))
                .shadow(color: .black.opacity(0.05), radius: 4)
                .shadow(color: .black.opacity(0.05), radius: 2)
        )
        .modifier(TapEmit(event: events["tap"]))
    }

    var body: some View {
        card
            .padding(.horizontal, 12)
            .padding(.top, 2)
            .frame(width: KChatMobile.screenWidth)
    }
}

/// message-status (Chat Action, Group Chat / 1.1 Default, 17832:144011): the line under the
/// user's last message, 24 high, everything at the right, 12 from the edge. Types sending, sent,
/// delivered (caption-s regular tertiary), error ("Not sent. Tap to retry" in sem.text.critical,
/// event retry), seen (one to three 12 round pictures, 2 apart) and more (three pictures and
/// "+3" in caption-m regular tertiary).
struct KCMessageStatus: View {
    let type: String
    let images: [String]
    let more: String?
    let event: String?

    var body: some View {
        HStack(spacing: 2) {
            Spacer(minLength: 0)
            switch type {
            case "seen", "more":
                ForEach(Array(images.prefix(3).enumerated()), id: \.offset) { _, image in
                    KCPicture(name: image).frame(width: 12, height: 12).clipShape(Circle())
                }
                if type == "more", let more, !more.isEmpty {
                    KCLine(text: more, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
                }
            case "error":
                KCLine(text: "Not sent. Tap to retry", style: TextStyles.captionS, weight: .regular, color: "sem.text.critical")
                    .modifier(TapEmit(event: event))
            default:
                KCLine(text: type == "sending" ? "Sending" : (type == "delivered" ? "Delivered" : "Sent"),
                       style: TextStyles.captionS, weight: .regular, color: "sem.text.tertiary")
            }
        }
        .padding(.horizontal, 12)
        .frame(width: KChatMobile.screenWidth, height: 24)
    }
}

/// sheet with top-sheet (Mobile Library; the e2e sheet 41476:591266): a bottom sheet, the full
/// width, sem.surface.primary with 32 top corners, its content slot under the top. top-sheet
/// types: handle (20 high: a 48 x 4 pill in sem.surface.alpha-bolder 8 from the top), title (48
/// high, 20 at the sides: the title in subheading-m semibold primary at the left), title-center
/// (the same, centred between two 40 side places), user (a 40 round picture, 12, the name in
/// body-l semibold). With a title the handle is drawn above it. Place the sheet in an over
/// layer at the bottom (`bottom: 0`), with a scrim Shape behind it when the page dims.
struct KCBottomSheet: View {
    let top: String
    let title: String
    let image: String?
    let height: CGFloat?
    let content: [ScreenNode]
    let context: RenderContext
    let path: String

    private var handle: some View {
        Capsule().fill(KChatMobile.color("sem.surface.alpha-bolder"))
            .frame(width: 48, height: 4)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, minHeight: 20, maxHeight: 20, alignment: .top)
    }

    @ViewBuilder private var titleRow: some View {
        switch top {
        case "title":
            KCLine(text: title, style: TextStyles.subheadingM, weight: .semibold, color: "sem.text.primary")
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .padding(.horizontal, 20)
        case "title-center":
            KCLine(text: title, style: TextStyles.subheadingM, weight: .semibold, color: "sem.text.primary")
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 72)
        case "user":
            HStack(spacing: 12) {
                KCAvatarImage(name: image, size: 40)
                KCLine(text: title, style: TextStyles.bodyL, weight: .semibold, color: "sem.text.primary")
                Spacer(minLength: 0)
            }
            .frame(minHeight: 48)
            .padding(.horizontal, 20)
        default:
            EmptyView()
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            handle
            titleRow
            NodeList(nodes: content, context: context, path: path + "/content")
        }
        .frame(width: KChatMobile.screenWidth)
        .frame(height: height, alignment: .top)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous)
                .fill(KChatMobile.color("sem.surface.primary"))
        )
    }
}

/// hint (Mobile Library): a line of help under a field or in a sheet. A 16 icon, 8, the text in
/// caption-m regular (13/18). States: normal (a primary alert-circle, tertiary text), info
/// (info-circle), success (check-circle), warning and error (alert-circle), each icon and text in
/// the state's colour (sem.icon.* and sem.text.*). icon false leaves the icon out.
struct KCHint: View {
    let state: String
    let text: String
    let icon: Bool

    private var look: (icon: String, iconColor: String, textColor: String) {
        switch state {
        case "error": return ("ic-line-alert-circle", "sem.icon.critical", "sem.text.critical")
        case "success": return ("ic-line-check-circle", "sem.icon.success", "sem.text.success")
        case "warning": return ("ic-line-alert-circle", "sem.icon.warning", "sem.text.warning")
        case "info": return ("ic-line-info-circle", "sem.icon.info", "sem.text.info")
        default: return ("ic-line-alert-circle", "sem.icon.primary", "sem.text.tertiary")
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if icon {
                IconView(name: look.icon, size: 16)
                    .foregroundStyle(KChatMobile.color(look.iconColor))
                    .padding(.top, 1)
            }
            Text(text)
                .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                .foregroundStyle(KChatMobile.color(look.textColor))
                .lineSpacing((TextStyles.captionM.lineHeight ?? 18) - TextStyles.captionM.size * 1.2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// badges (Mobile Library, 152 variants). Types dot (8 / 10 for XS / S), number (18 / 20 high,
/// at least as wide, 2 at the sides, caption-s medium) and label (20 / 24 high, 6 at the sides,
/// caption-m, regular at XS and medium at S). Shape rounded (a pill) or square (radius 2 for a
/// dot, 4 otherwise). Fill subtle: brand on sem.surface.active, gray on sem.surface.secondary,
/// white on sem.surface.primary, warning / critical / success on their pale surfaces, text in the
/// tone (gray and white: primary). Fill solid: sem.surface.brand, primary-inv (gray),
/// warning-alt, critical-alt, success-alt, with white text (gray: sem.text.primary-inv). Fill
/// none (labels only): no background.
struct KCBadge: View {
    let type: String
    let size: String
    let tone: String
    let fill: String
    let square: Bool
    let text: String

    private var small: Bool { size.uppercased() == "XS" }
    private var background: String? {
        switch (fill, tone) {
        case ("none", _): return nil
        case ("solid", "brand"): return "sem.surface.brand"
        case ("solid", "gray"): return "sem.surface.primary-inv"
        case ("solid", "white"): return "sem.surface.primary"
        case ("solid", let t): return "sem.surface.\(t)-alt"
        case (_, "brand"): return "sem.surface.active"
        case (_, "gray"): return "sem.surface.secondary"
        case (_, "white"): return "sem.surface.primary"
        case (_, let t): return "sem.surface.\(t)"
        }
    }
    private var textColor: String {
        if fill == "solid" { return tone == "gray" ? "sem.text.primary-inv" : (tone == "white" ? "sem.text.primary" : "sem.text.primary-ist") }
        switch tone {
        case "gray", "white": return "sem.text.primary"
        default: return "sem.text.\(tone)"
        }
    }

    private func shape<S: ShapeStyle>(_ style: S) -> some View {
        RoundedRectangle(cornerRadius: square ? (type == "dot" ? 2 : 4) : 999, style: .continuous).fill(style)
    }

    var body: some View {
        let bg = background.map { KChatMobile.color($0) } ?? .clear
        switch type {
        case "dot":
            shape(bg).frame(width: small ? 8 : 10, height: small ? 8 : 10)
        case "label":
            let style = TextStyles.captionM
            Text(text)
                .font(.token(style.family, size: style.size).weight(small ? .regular : .medium))
                .foregroundStyle(KChatMobile.color(textColor))
                .lineLimit(1)
                .padding(.horizontal, 6)
                .frame(height: small ? 20 : 24)
                .background(shape(bg))
                .fixedSize()
        default:
            let side: CGFloat = small ? 18 : 20
            Text(text)
                .font(.token(TextStyles.captionS.family, size: TextStyles.captionS.size).weight(.medium))
                .foregroundStyle(KChatMobile.color(textColor))
                .lineLimit(1)
                .padding(.horizontal, 2)
                .frame(minWidth: side, minHeight: side, maxHeight: side)
                .background(shape(bg))
                .fixedSize()
        }
    }
}

/// checkbox and radio (Mobile Library), 20 or 16. Off: sem.surface.primary with a 1
/// sem.border.bold edge; on: sem.surface.brand with Figma's white tick (checkbox; its exact
/// shape, 12 x 9 at 4,6 in the 20) or an 8 white dot (radio). Checkbox radius 4, or round with
/// circle. Disabled: the whole control at 30%. Event change.
struct KCCheckControl: View {
    let round: Bool
    let radio: Bool
    let checked: Bool
    let disabled: Bool
    let size: CGFloat
    let event: String?

    private struct Tick: Shape {
        func path(in rect: CGRect) -> Path {
            // Figma's tick outline in its 20 box, offset 4.13, 5.69.
            let k = rect.width / 20
            let pts: [CGPoint] = [(4.5368, 6.1283), (10.6651, 0), (11.902, 1.237), (4.5368, 8.6022), (0, 4.0654), (1.237, 2.8285)]
                .map { CGPoint(x: (4.13 + $0.0) * k + rect.minX, y: (5.69 + $0.1) * k + rect.minY) }
            var p = Path()
            p.addLines(pts)
            p.closeSubpath()
            return p
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: round || radio ? size / 2 : 4, style: .continuous)
        ZStack {
            if checked {
                shape.fill(KChatMobile.color("sem.surface.brand"))
                if radio {
                    Circle().fill(KChatMobile.color("sem.icon.primary-ist")).frame(width: 8, height: 8)
                } else {
                    Tick().fill(KChatMobile.color("sem.icon.primary-ist"))
                }
            } else {
                shape.fill(KChatMobile.color("sem.surface.primary"))
                    .overlay(shape.strokeBorder(KChatMobile.color("sem.border.bold"), lineWidth: 1))
            }
        }
        .frame(width: size, height: size)
        .opacity(disabled ? 0.3 : 1)
        .modifier(TapEmit(event: event))
    }
}

/// tabs2 (Mobile Library, Items 2 to 7; Invite, the group profile's Members / Media / Links /
/// Files): line tabs, 40 high, 16 at the sides and 16 apart, a 1 sem.border.base line along the
/// bottom. Each tab has 4 at the sides and its label in body-s: the chosen one semibold primary
/// on a 2 sem.border.boldest underline, the others medium secondary. Events tap1 ... tap7.
struct KCTabs: View {
    let tabs: [String]
    let selected: Int
    let events: [String: String]
    var body: some View {
        HStack(spacing: 16) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { i, tab in
                let on = i + 1 == selected
                KCLine(text: tab, style: TextStyles.bodyS, weight: on ? .semibold : .medium, color: on ? "sem.text.primary" : "sem.text.secondary")
                    .padding(.horizontal, 4)
                    .frame(height: 40)
                    .overlay(alignment: .bottom) {
                        if on { Rectangle().fill(KChatMobile.color("sem.border.boldest")).frame(height: 2) }
                    }
                    .modifier(TapEmit(event: events["tap\(i + 1)"]))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(width: KChatMobile.screenWidth, height: 40)
        .overlay(alignment: .bottom) { Rectangle().fill(KChatMobile.color("sem.border.base")).frame(height: 1) }
    }
}

/// tooltips (Mobile Library): a card, radius 12, 12 inside, the text in body-s regular, and a
/// 14 x 8 arrow. Dark: sem.surface.secondary-inv, text sem.text.primary-inv. Light:
/// sem.surface.primary, text sem.text.secondary. Arrow up-left (20 from the left), up (centred),
/// up-right (20 from the right), down (centred under it), left and right (on the side, 16 from
/// the top). close (Figma Skip): a 14 x-close after the text, event close. action (Figma Link):
/// a Primary S button after the text, event action.
struct KCTooltip: View {
    let arrow: String
    let light: Bool
    let text: String
    let close: Bool
    let action: String?
    let events: [String: String]

    private var fill: Color { KChatMobile.color(light ? "sem.surface.primary" : "sem.surface.secondary-inv") }

    private struct Triangle: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.midX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.closeSubpath()
            return p
        }
    }

    private var card: some View {
        HStack(spacing: 8) {
            Text(text)
                .font(.token(TextStyles.bodyS.family, size: TextStyles.bodyS.size))
                .foregroundStyle(KChatMobile.color(light ? "sem.text.secondary" : "sem.text.primary-inv"))
                .fixedSize(horizontal: false, vertical: true)
            if let action, !action.isEmpty {
                Spacer(minLength: 0)
                KCLine(text: action, style: TextStyles.captionM, weight: .medium, color: "sem.text.primary-ist")
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(Capsule().fill(KChatMobile.color("comp.button.primary.fill")))
                    .modifier(TapEmit(event: events["action"]))
            }
            if close {
                IconView(name: "ic-line-x-mark", size: 14)
                    .foregroundStyle(KChatMobile.color(light ? "sem.icon.secondary" : "sem.icon.primary-inv"))
                    .modifier(TapEmit(event: events["close"]))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(fill))
    }

    var body: some View {
        switch arrow {
        case "left", "right":
            HStack(alignment: .top, spacing: 0) {
                if arrow == "left" { Triangle().fill(fill).frame(width: 14, height: 8).rotationEffect(.degrees(-90)).frame(width: 8, height: 14).padding(.top, 16) }
                card
                if arrow == "right" { Triangle().fill(fill).frame(width: 14, height: 8).rotationEffect(.degrees(90)).frame(width: 8, height: 14).padding(.top, 16) }
            }
        case "down":
            VStack(spacing: 0) {
                card
                Triangle().fill(fill).frame(width: 14, height: 8).rotationEffect(.degrees(180))
            }
        default:
            VStack(alignment: arrow == "up" ? .center : (arrow == "up-right" ? .trailing : .leading), spacing: 0) {
                Triangle().fill(fill).frame(width: 14, height: 8).padding(.horizontal, arrow == "up" ? 0 : 20)
                card
            }
        }
    }
}

/// skeleton-body-text and skeleton-thumbnail (Mobile Library): grey stand-ins while a list
/// loads, sem.surface.alpha-bold. Text: 1 to 6 bars, 8 high, radius 4, 12 apart, all the given
/// width (250 in Figma's component). Thumbnail: a square, extraSmall 24, small 40, medium 60
/// (radius 4), large 80 (radius 12).
struct KCSkeleton: View {
    let type: String
    let lines: Int
    let width: CGFloat?
    let size: String

    var body: some View {
        let fill = KChatMobile.color("sem.surface.alpha-bold")
        if type == "thumbnail" {
            let side: CGFloat = ["extraSmall": 24, "small": 40, "medium": 60, "large": 80][size] ?? 40
            RoundedRectangle(cornerRadius: size == "large" ? 12 : 4).fill(fill).frame(width: side, height: side)
        } else if type == "display" {
            // skeleton-display-text: one bar, 12 (small), 16 (medium & large) or 24 (extraLarge) high.
            let h: CGFloat = ["small": 12, "medium": 16, "large": 16, "extraLarge": 24][size] ?? 16
            RoundedRectangle(cornerRadius: 4).fill(fill).frame(width: width ?? 120, height: h)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(0..<max(1, min(lines, 6)), id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 4).fill(fill).frame(width: width ?? 250, height: 8)
                }
            }
        }
    }
}

/// fields (Mobile Library, "input name"; Create Gathering, Add to contact): a white card, radius
/// 12, 12 inside, 12 apart. The label in body-s medium secondary with the counter ("0/80") in
/// caption-m regular secondary at the right; under it the value in 18 semibold secondary, or the
/// placeholder at 50%. States: default, focus (a 1.5 x 28 caret in sem.icon.primary before the
/// placeholder), filled, typing (the caret after the value), disabled (label, counter and text in
/// sem.text.quaternary), error (the counter in sem.text.critical, the caret after the value).
/// Event field.
struct KCLabeledField: View {
    let label: String
    let placeholder: String
    let value: String?
    let counter: String?
    let state: String
    /// field Type "Input Title" (Create Gathering): the value in primary instead of secondary.
    var strong: Bool = false
    let event: String?

    private var caret: some View {
        Rectangle().fill(KChatMobile.color("sem.icon.primary")).frame(width: 1.5, height: 28)
    }

    var body: some View {
        let muted = state == "disabled"
        let textColor = muted ? "sem.text.quaternary" : "sem.text.secondary"
        let filled = !(value ?? "").isEmpty
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                KCLine(text: label, style: TextStyles.bodyS, weight: .medium, color: textColor)
                Spacer(minLength: 0)
                if let counter, !counter.isEmpty {
                    KCLine(text: counter, style: TextStyles.captionM, weight: .regular, color: state == "error" ? "sem.text.critical" : textColor)
                }
            }
            .frame(height: 22)
            HStack(spacing: 0) {
                if state == "focus" && !filled { caret }
                Text(filled ? value! : placeholder)
                    .font(.token(TextStyles.bodyL.family, size: 18).weight(.semibold))
                    .foregroundStyle(KChatMobile.color(filled && strong && !muted ? "sem.text.primary" : textColor))
                    .opacity(filled ? 1 : 0.5)
                    .lineLimit(1)
                if (state == "typing" || state == "error") && filled { caret }
                Spacer(minLength: 0)
            }
            .frame(height: state == "focus" || state == "typing" || state == "error" ? 28 : 26)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .modifier(TapEmit(event: event))
    }
}

/// The video player bar (File and Media Sharing, video preview 48109:449091): 393 x 60 with the
/// row at its bottom 40, 6 at the sides, 6 apart. play-pause: an 18 white pause (playing) or
/// play icon in a 48 box; the timeline, 8 high, radius 8, white at 40% with the played part in
/// sem.surface.primary-sta; sound-element: an 18 white speaker in a 48 box (crossed when muted).
/// Events playPause, mute.
struct KCVideoControls: View {
    let playing: Bool
    let progress: Double
    let muted: Bool
    let events: [String: String]

    private func button(_ icon: String, _ event: String?) -> some View {
        IconView(name: icon, size: 18)
            .foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
            .frame(width: 48, height: 48)
            .modifier(TapEmit(event: event))
    }

    var body: some View {
        HStack(spacing: 6) {
            button(playing ? "ic-solid-pause" : "ic-solid-play", events["playPause"])
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.4))
                    RoundedRectangle(cornerRadius: 8).fill(KChatMobile.color("sem.surface.primary-sta"))
                        .frame(width: g.size.width * min(max(progress, 0), 1))
                }
            }
            .frame(height: 8)
            button(muted ? "ic-solid-volume-slash" : "ic-solid-volume-high", events["mute"])
        }
        .padding(.horizontal, 6)
        .frame(height: 40)
        .padding(.top, 20)
        .frame(width: KChatMobile.screenWidth, height: 60)
    }
}

/// standard-navigation, Type private, Right Action three-icons (older "[KChat] Design System"
/// library; Home / 1.1 Message, 13186:174710): 393 x 48, 16 on the left, 8 on the right. The
/// title in subheading-m semibold primary, and a pill (comp.nav.fill, soft shadows 6 and 2) of up
/// to three 44 nav buttons, 2 apart, each a 20 primary icon. Place it at y 50 in an over layer.
/// The other standard-navigation types are drawn by TopNav (default with a title and rightIcon
/// covers Type grey and default). Events tap1, tap2, tap3.
struct KCStandardNavigation: View {
    let title: String
    let icons: [String]
    let events: [String: String]
    var body: some View {
        HStack(spacing: 0) {
            KCLine(text: title, style: TextStyles.subheadingM, weight: .semibold, color: "sem.text.primary")
            Spacer(minLength: 0)
            HStack(spacing: 2) {
                ForEach(Array(icons.prefix(3).enumerated()), id: \.offset) { i, icon in
                    IconView(name: icon, size: 20)
                        .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        .frame(width: 44, height: 44)
                        .modifier(TapEmit(event: events["tap\(i + 1)"]))
                }
            }
            .background(Capsule().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
        }
        .padding(.leading, 16)
        .padding(.trailing, 8)
        .frame(width: KChatMobile.screenWidth, height: 48)
    }
}

/// Type of notifications (a local component of the KChat Core Mobile file; Invites,
/// 34759:151555): one row of the Invites list. 393 wide, 8 above and below, 16 on the left, 20 on
/// the right; unread rows on sem.surface.active. A 48 picture in a 52 sem.surface.base-alt ring
/// (two halves for a group with image2; square with radius 12 for a community crest), 12, then the
/// name in body-s semibold primary and the message in caption-m regular tertiary (**bold** parts
/// in semibold primary). Options: place (a 2 dot, "From" in caption-s secondary and a pale brand
/// pill with a 16 picture and the place in caption-s medium brand), chip (a grey pill with a 14
/// group icon and the text in caption-s tertiary: a gathering's group), action (a Gray S button at
/// the right: Cancel, View), respond (Accept, Primary S, and Decline, Gray S, sharing the width
/// under the text, 8 apart). Events tap, action, accept, decline.
struct KCInviteRow: View {
    let name: String
    let message: String
    let image: String?
    let image2: String?
    let square: Bool
    let place: String?
    let placeImage: String?
    let chip: String?
    let action: String?
    let respond: Bool
    let unread: Bool
    let events: [String: String]

    private func button(_ label: String, primary: Bool, event: String?) -> some View {
        KCLine(text: label, style: TextStyles.captionM, weight: .semibold, color: primary ? "sem.text.primary-ist" : "sem.text.primary")
            .padding(.horizontal, 12)
            .frame(height: 32)
            .frame(maxWidth: respond ? .infinity : nil)
            .background(Capsule().fill(KChatMobile.color(primary ? "comp.button.primary.fill" : "comp.button.secondary.fill")))
            .modifier(TapEmit(event: event))
    }

    @ViewBuilder private var picture: some View {
        if let image2, !image2.isEmpty {
            HStack(spacing: 2) {
                KCPicture(name: image).frame(width: 23, height: 48).clipped()
                KCPicture(name: image2).frame(width: 23, height: 48).clipped()
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())
        } else if square {
            KCPicture(name: image).frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        } else {
            KCAvatarImage(name: image, size: 48)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            picture
                .frame(width: 52, height: 52)
                .background(Group {
                    if square { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.base-alt")) }
                    else { Circle().fill(KChatMobile.color("sem.surface.base-alt")) }
                })
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 6) {
                            KCLine(text: name, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary").layoutPriority(1)
                            if let place, !place.isEmpty {
                                Circle().fill(KChatMobile.color("sem.icon.tertiary")).frame(width: 2, height: 2)
                                KCLine(text: "From", style: TextStyles.captionS, weight: .regular, color: "sem.text.secondary").fixedSize()
                                HStack(spacing: 4) {
                                    KCPicture(name: placeImage).frame(width: 16, height: 16).clipShape(RoundedRectangle(cornerRadius: 4))
                                    KCLine(text: place, style: TextStyles.captionS, weight: .medium, color: "sem.text.brand")
                                }
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(KChatMobile.color("sem.surface.active")))
                            }
                        }
                        .frame(height: place == nil ? 22 : 26, alignment: .leading)
                        kcRich(message, style: TextStyles.captionM, color: "sem.text.tertiary", strongColor: "sem.text.primary")
                            .lineLimit(1)
                            .frame(height: 18)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let action, !action.isEmpty, !respond {
                        button(action, primary: false, event: events["action"])
                    }
                }
                if let chip, !chip.isEmpty {
                    HStack(spacing: 2) {
                        IconView(name: "ic-line-user-group", size: 14).foregroundStyle(KChatMobile.color("sem.icon.tertiary"))
                        KCLine(text: chip, style: TextStyles.captionS, weight: .regular, color: "sem.text.tertiary")
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(KChatMobile.color("sem.surface.secondary")))
                    .padding(.top, -2)
                }
                if respond {
                    HStack(spacing: 8) {
                        button("Accept", primary: true, event: events["accept"])
                        button("Decline", primary: false, event: events["decline"])
                    }
                    .padding(.top, 2)
                }
            }
            .padding(.top, respond || chip != nil ? 0 : 6)
        }
        .padding(.top, 8)
        .padding(.bottom, 8)
        .padding(.leading, 16)
        .padding(.trailing, 20)
        .frame(width: KChatMobile.screenWidth, alignment: .leading)
        .background(unread ? KChatMobile.color("sem.surface.active") : Color.clear)
        .modifier(TapEmit(event: events["tap"]))
    }
}

/// test-component/community-card-op1 (Mobile Library; Explore Community 23747:45811). A white
/// card, radius 14, soft shadows. sm (361 x 72): the 72 picture (radius 14), 12, the name in
/// body-s semibold primary, then the metas 4 under it: a 16 user-group-alt and the members, 12, a
/// 16 crown and the level (icons sem.icon.primary at 30%, text caption-m regular tertiary); a 32 sem.surface.secondary square in the top-right corner (radius 8 at
/// the bottom-left) with the category's 16 icon in secondary. md (176 x 234) and lg (360 x 290):
/// the cover picture (96 / 112 high) with an optional tag pill, then 12 inside: the name (16 /
/// 20 semibold), the friends line (three 24 pictures overlapping by 8, "3 friends joined" in
/// caption-m tertiary), about (lg, caption-m primary, two lines), a hairline, the gatherings line
/// with a 16 calendar and the metas. md and lg are built from the component set, not compared
/// with a screen yet. Event tap.
struct KCCommunityCard: View {
    let size: String
    let name: String
    let image: String?
    let members: String?
    let level: String?
    let icon: String?
    let tag: String?
    let about: String?
    let gatherings: String?
    let friends: String?
    let friendImages: [String]
    let verified: Bool
    let event: String?

    private func meta(_ icon: String, _ text: String?) -> some View {
        Group {
            if let text, !text.isEmpty {
                HStack(spacing: 6) {
                    // Figma binds sem.icon.primary; the frame shows it at 30% (measured 187,187,191).
                    IconView(name: icon, size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary")).opacity(0.3)
                    KCLine(text: text, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
                }
            }
        }
    }

    private var metas: some View {
        HStack(spacing: 12) { meta("ic-solid-user-group-alt", members); meta("ic-solid-crown", level) }
    }

    @ViewBuilder private var friendsLine: some View {
        if let friends, !friends.isEmpty {
            HStack(spacing: 4) {
                HStack(spacing: -8) {
                    ForEach(Array(friendImages.prefix(3).enumerated()), id: \.offset) { _, img in
                        KCAvatarImage(name: img, size: 24).overlay(Circle().strokeBorder(KChatMobile.color("sem.border.outer-base-alt"), lineWidth: 1.5))
                    }
                }
                KCLine(text: friends, style: TextStyles.captionM, weight: .regular, color: "sem.text.tertiary")
            }
        }
    }

    var body: some View {
        Group {
            if size == "sm" {
                HStack(spacing: 12) {
                    KCPicture(name: image).frame(width: 72, height: 72).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        KCLine(text: name, style: TextStyles.bodyS, weight: .semibold, color: "sem.text.primary")
                        friendsLine
                        metas
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.trailing, 12)
                .frame(width: 361, height: 72)
                .overlay(alignment: .topTrailing) {
                    if let icon, !icon.isEmpty {
                        IconView(name: icon, size: 16)
                            .foregroundStyle(KChatMobile.color("sem.icon.secondary"))
                            .frame(width: 32, height: 32)
                            .background(UnevenRoundedRectangle(bottomLeadingRadius: 8, style: .continuous).fill(KChatMobile.color("sem.surface.secondary")))
                    }
                }
            } else {
                let large = size == "lg"
                VStack(alignment: .leading, spacing: 0) {
                    KCPicture(name: image)
                        .frame(height: large ? 112 : 96)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .overlay(alignment: .topLeading) {
                            if let tag, !tag.isEmpty {
                                KCLine(text: tag, style: TextStyles.captionS, weight: .medium, color: "sem.text.primary")
                                    .padding(.horizontal, 8)
                                    .frame(height: 24)
                                    .background(Capsule().fill(KChatMobile.color("sem.surface.primary")))
                                    .overlay(Capsule().strokeBorder(KChatMobile.color("sem.border.base"), lineWidth: 1))
                                    .padding(12)
                            }
                        }
                    VStack(alignment: .leading, spacing: large ? 12 : 8) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 4) {
                                KCLine(text: name, style: large ? TextStyles.subheadingM : TextStyles.bodyM, weight: .semibold, color: "sem.text.primary")
                                if verified { IconView(name: "icc-badge-verified", size: 20) }
                            }
                            friendsLine
                            if large, let about, !about.isEmpty {
                                Text(about)
                                    .font(.token(TextStyles.captionM.family, size: TextStyles.captionM.size))
                                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                                    .lineLimit(2)
                            }
                        }
                        Rectangle().fill(KChatMobile.color("sem.border.base")).frame(height: 1)
                        HStack(spacing: 8) {
                            if let gatherings, !gatherings.isEmpty {
                                HStack(spacing: 4) {
                                    IconView(name: "ic-solid-calendar-02", size: 16).foregroundStyle(KChatMobile.color("sem.icon.tertiary"))
                                    KCLine(text: gatherings, style: TextStyles.captionM, weight: .medium, color: "sem.text.tertiary")
                                }
                            }
                            Spacer(minLength: 0)
                            if large { metas }
                        }
                        if !large { metas }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                }
                .frame(width: large ? 360 : 176)
            }
        }
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: size == "sm" ? 3 : 6, y: size == "sm" ? 0 : 8)
        .shadow(color: .black.opacity(0.05), radius: 1)
        .modifier(TapEmit(event: event))
    }
}

/// search-box, Type community (local; Explore Community 23747:45811): an optional 44 back button,
/// 8, then a 40 pill on sem.surface.secondary, 12 inside on the left: a 20 search icon, 8, the
/// value in body-s medium primary (with a primary caret when focused) or the placeholder in
/// tertiary; on the right a 32 subject chip (radius 14, 6 inside): a 20 brand icon, the subject in
/// caption-m medium primary and a 16 chevron-down. Events tapLead, tapSubject.
struct KCSearchBox: View {
    let placeholder: String
    let value: String?
    let focus: Bool
    let subject: String?
    let subjectIcon: String
    let back: Bool
    let events: [String: String]
    var body: some View {
        HStack(spacing: 8) {
            if back {
                // Figma: a primary arrow here (KCNavButton's is brand).
                IconView(name: "ic-line-arrow-left", size: 20)
                    .foregroundStyle(KChatMobile.color("sem.icon.primary"))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(KChatMobile.color("comp.nav.fill")).kcSoftShadow(6, 2))
                    .modifier(TapEmit(event: events["tapLead"]))
            }
            HStack(spacing: 8) {
                IconView(name: "ic-line-search", size: 20).foregroundStyle(KChatMobile.color("sem.icon.primary"))
                HStack(spacing: 0) {
                    if let value, !value.isEmpty {
                        KCLine(text: value, style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    } else if !focus {
                        KCLine(text: placeholder, style: TextStyles.bodyS, weight: .regular, color: "sem.text.tertiary")
                    }
                    if focus { Rectangle().fill(KChatMobile.color("sem.text.primary")).frame(width: 1.5, height: 20) }
                }
                Spacer(minLength: 0)
                if let subject, !subject.isEmpty {
                    HStack(spacing: 6) {
                        IconView(name: subjectIcon, size: 20).foregroundStyle(KChatMobile.color("sem.icon.brand"))
                        HStack(spacing: 2) {
                            KCLine(text: subject, style: TextStyles.captionM, weight: .medium, color: "sem.text.primary")
                            IconView(name: "ic-line-chevron-down", size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary"))
                        }
                    }
                    .padding(6)
                    .modifier(TapEmit(event: events["tapSubject"]))
                    .padding(.trailing, 2)
                }
            }
            .padding(.leading, 12)
            .frame(height: 40)
            .background(Capsule().fill(KChatMobile.color("sem.surface.secondary")))
        }
        .padding(.horizontal, 16)
        .frame(width: KChatMobile.screenWidth)
    }
}

/// bottom-dock (Mobile Library; Create Gathering, onboarding): the buttons at the bottom of a
/// screen, 20 inside. Vertical: the Primary L button full width, then an optional Gray L button
/// (12 apart) or a hint (16 under it). Horizontal: Gray L and Primary L side by side, 12 apart.
/// No background. Place it in an over layer at the bottom (bottom 34 above the home indicator).
/// Events primary, secondary.
struct KCBottomDock: View {
    let primary: String
    let secondary: String?
    let horizontal: Bool
    let hint: String?
    let disabled: Bool
    let events: [String: String]

    private func button(_ label: String, primary isPrimary: Bool) -> some View {
        KCLine(text: label, style: TextStyles.bodyS, weight: .semibold, color: isPrimary ? "sem.text.primary-ist" : "sem.text.primary")
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Capsule().fill(KChatMobile.color(isPrimary ? "comp.button.primary.fill" : "comp.button.secondary.fill")))
            .opacity(isPrimary && disabled ? 0.3 : 1)
            .modifier(TapEmit(event: isPrimary && disabled ? nil : events[isPrimary ? "primary" : "secondary"]))
    }

    var body: some View {
        Group {
            if horizontal {
                HStack(spacing: 12) {
                    button(secondary ?? "Cancel", primary: false)
                    button(primary, primary: true)
                }
            } else {
                VStack(alignment: .leading, spacing: secondary != nil ? 12 : 16) {
                    button(primary, primary: true)
                    if let secondary, !secondary.isEmpty { button(secondary, primary: false) }
                    else if let hint, !hint.isEmpty { KCHint(state: "normal", text: hint, icon: true) }
                }
            }
        }
        .padding(20)
        .frame(width: KChatMobile.screenWidth)
    }
}

/// progress-bar (Mobile Library): 4 high, a full pill. Track: sem.surface.alpha-bolder (neutral,
/// brand) or sem.surface.hover-sta (white). Determinate (`value` 0 to 1): the filled part in
/// comp.progressing.fill-start (neutral), sem.border.brand or sem.border.white. Indeterminate (no
/// value): a 120 piece 64 from the start fading from fill-start to fill-end (Figma's gradient;
/// the Player draws it still).
struct KCProgressBar: View {
    let style: String
    let value: Double?
    let width: CGFloat

    var body: some View {
        let track = KChatMobile.color(style == "white" ? "sem.surface.hover-sta" : "sem.surface.alpha-bolder")
        let fill = KChatMobile.color(style == "white" ? "sem.border.white" : (style == "brand" ? "sem.border.brand" : "comp.progressing.fill-start"))
        ZStack(alignment: .leading) {
            Capsule().fill(track)
            if let value {
                Capsule().fill(fill).frame(width: width * min(max(value, 0), 1))
            } else {
                Capsule()
                    .fill(LinearGradient(colors: [fill, fill.opacity(0)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: 120)
                    .offset(x: 64)
            }
        }
        .frame(width: width, height: 4)
        .clipShape(Capsule())
    }
}

/// field-large (Mobile Library; profile settings, display name): 56 high, radius 14, on
/// sem.surface.secondary-alt, 12 at the sides. Empty: the label as the placeholder in body-s
/// regular tertiary. With a value: the label small above (11, regular tertiary) and the value in
/// body-s medium primary, 2 apart (with a 1.5 primary caret when focused). Event field.
struct KCFloatingField: View {
    let label: String
    let value: String?
    let focus: Bool
    let event: String?
    var body: some View {
        let filled = !(value ?? "").isEmpty
        VStack(alignment: .leading, spacing: 2) {
            if filled || focus {
                Text(label)
                    .font(.token(TextStyles.bodyS.family, size: 11))
                    .foregroundStyle(KChatMobile.color("sem.text.tertiary"))
                    .frame(height: 14)
                HStack(spacing: 0) {
                    KCLine(text: value ?? "", style: TextStyles.bodyS, weight: .medium, color: "sem.text.primary")
                    if focus { Rectangle().fill(KChatMobile.color("sem.text.primary")).frame(width: 1.5, height: 20) }
                }
            } else {
                KCLine(text: label, style: TextStyles.bodyS, weight: .regular, color: "sem.text.tertiary")
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 56, maxHeight: 56, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.secondary-alt")))
        .modifier(TapEmit(event: event))
    }
}

/// A choice row of sheet/create-event (skill level, sport type; Mobile Library, Community file):
/// 12 above and below, the label in body-s regular primary and a 20 square Checkbox at the right,
/// 16 apart, a 1 sem.border.base line under it. Figma binds the older token names here
/// (text/heading, surface/action: an orange tick); drawn with KChat's tokens (a brand tick).
/// Event change.
struct KCCheckRow: View {
    let label: String
    let checked: Bool
    let divider: Bool
    let event: String?
    var body: some View {
        HStack(spacing: 16) {
            KCLine(text: label, style: TextStyles.bodyS, weight: .regular, color: "sem.text.primary")
            Spacer(minLength: 0)
            KCCheckControl(round: false, radio: false, checked: checked, disabled: false, size: 20, event: nil)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            if divider { Rectangle().fill(KChatMobile.color("sem.border.base")).frame(height: 1) }
        }
        .contentShape(Rectangle())
        .modifier(TapEmit(event: event))
    }
}

/// The participants stepper of sheet/create-event: a 32 round outlined button (1
/// sem.border.boldest; Figma: the old border/darkest) with a 20 minus, 28, the number in 49
/// semibold primary (a 2 primary caret after it when focused), 28, the plus button. 64 above and
/// below. Events minus, plus.
struct KCStepper: View {
    let value: String
    let focus: Bool
    let events: [String: String]
    private func round(_ icon: String, _ event: String?) -> some View {
        IconView(name: icon, size: 20)
            .foregroundStyle(KChatMobile.color("sem.icon.primary"))
            .frame(width: 32, height: 32)
            .overlay(Circle().strokeBorder(KChatMobile.color("sem.border.boldest"), lineWidth: 1))
            .modifier(TapEmit(event: event))
    }
    var body: some View {
        HStack(spacing: 28) {
            round("ic-line-minus", events["minus"])
            HStack(spacing: 0) {
                Text(value)
                    .font(.token(TextStyles.bodyS.family, size: 49).weight(.semibold))
                    .foregroundStyle(KChatMobile.color("sem.text.primary"))
                if focus { Rectangle().fill(KChatMobile.color("sem.text.primary")).frame(width: 2, height: 62) }
            }
            .frame(height: 62)
            round("ic-line-plus", events["plus"])
        }
        .padding(.vertical, 64)
        .frame(maxWidth: .infinity)
    }
}

/// The Start / End switch of sheet/create-event (gathering time): 60 high, radius 16,
/// sem.surface.secondary (Figma: the old surface/surface2), 4 inside, two halves. Each half: the
/// label in caption-m medium and the date in 16 semibold, centred; the chosen half is white
/// (radius 12) with primary text, the other secondary. Events tapStart, tapEnd.
struct KCTimeTabs: View {
    let start: String
    let end: String
    let selected: String
    let events: [String: String]
    private func half(_ label: String, _ value: String, on: Bool, _ event: String?) -> some View {
        VStack(spacing: 0) {
            KCLine(text: label, style: TextStyles.captionM, weight: .medium, color: on ? "sem.text.primary" : "sem.text.secondary")
            Text(value)
                .font(.token(TextStyles.bodyM.family, size: 16).weight(.semibold))
                .foregroundStyle(KChatMobile.color(on ? "sem.text.primary" : "sem.text.secondary"))
                .lineLimit(1)
                .frame(height: 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(on ? KChatMobile.color("sem.surface.primary") : Color.clear))
        .modifier(TapEmit(event: event))
    }
    var body: some View {
        HStack(spacing: 4) {
            half("Start", start, on: selected == "start", events["tapStart"])
            half("End", end, on: selected == "end", events["tapEnd"])
        }
        .padding(4)
        .frame(height: 60)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(KChatMobile.color("sem.surface.secondary")))
    }
}

/// tag-icon (local, Community file: choosing a community's category): 112 x 68, radius 12, white
/// with a 1 sem.border.base edge, 12 / 12 / 8 / 12 inside, 6 apart: the 24 category icon
/// (icon-categories, primary) over the label in caption-m medium primary. Active: a 1.5
/// sem.border.brand edge and the label semibold (Figma's active icon is a filled glyph; the
/// outline icon is drawn). Event tap.
struct KCTagIcon: View {
    let label: String
    let icon: String
    let active: Bool
    let event: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            IconView(name: icon, size: 24).foregroundStyle(KChatMobile.color("sem.icon.primary"))
            KCLine(text: label, style: TextStyles.captionM, weight: active ? .semibold : .medium, color: "sem.text.primary")
        }
        .padding(.top, 12).padding(.horizontal, 12).padding(.bottom, 8)
        .frame(width: 112, height: 68, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(KChatMobile.color("sem.surface.primary")))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
            .strokeBorder(KChatMobile.color(active ? "sem.border.brand" : "sem.border.base"), lineWidth: active ? 1.5 : 1))
        .modifier(TapEmit(event: event))
    }
}

/// Title (local, Community file: the community or gathering name at the top of a creation form):
/// a white 56 field, 12 inside: a 24 edit-alt icon in a 32 box, 12, the name in 16 semibold
/// secondary (the placeholder too, as in Figma). Typing: a 1.5 x 28 brand caret after the value.
/// Event field.
struct KCNameField: View {
    let placeholder: String
    let value: String?
    let focus: Bool
    let event: String?
    var body: some View {
        HStack(spacing: 12) {
            IconView(name: "ic-line-edit-alt", size: 24).foregroundStyle(KChatMobile.color("sem.icon.primary")).frame(width: 32, height: 32)
            HStack(spacing: 0) {
                Text((value ?? "").isEmpty ? placeholder : value!)
                    .font(.token(TextStyles.bodyM.family, size: 16).weight(.semibold))
                    .foregroundStyle(KChatMobile.color("sem.text.secondary"))
                    .lineLimit(1)
                if focus { Rectangle().fill(KChatMobile.color("sem.icon.brand")).frame(width: 1.5, height: 28) }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(height: 56)
        .background(KChatMobile.color("sem.surface.primary"))
        .modifier(TapEmit(event: event))
    }
}

/// item (local, Community file: the weekday of a repeating gathering, Create Gathering / 1.1.3
/// Repeats): a 40 circle with the day ("Mo") in 16 medium. Default: sem.surface.primary,
/// secondary text; pressed: sem.surface.secondary; active: sem.surface.primary-inv with
/// sem.text.primary-inv. Event tap.
struct KCDayChip: View {
    let label: String
    let state: String
    let event: String?
    var body: some View {
        Text(label)
            .font(.token(TextStyles.bodyM.family, size: 16).weight(.medium))
            .foregroundStyle(KChatMobile.color(state == "active" ? "sem.text.primary-inv" : "sem.text.secondary"))
            .frame(width: 40, height: 40)
            .background(Circle().fill(KChatMobile.color(state == "active" ? "sem.surface.primary-inv" : (state == "pressed" ? "sem.surface.secondary" : "sem.surface.primary"))))
            .modifier(TapEmit(event: event))
    }
}

/// test-component/finish-community-2 (local test component, Community file; Communities/chat
/// 23835:93722): a 361 card, radius 14, sem.surface.base-alt with a 0.5 sem.surface.tertiary
/// edge and soft shadows, 12 / 14 / 10 / 14 inside. A 20 user-group-edit icon, the step ("Step 1
/// of 3:") in 14 semibold primary and the title in 14 regular primary; the message in 14 regular
/// tertiary; the action ("Try out ›") in caption-m medium brand; at the right a 36 progress ring
/// (sem.surface.active, the done part in brand as the frame shows it). Events tap, action.
struct KCSetupCard: View {
    let step: String
    let title: String
    let message: String
    let action: String
    let progress: Double
    let events: [String: String]
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    IconView(name: "ic-solid-user-group-edit", size: 20).foregroundStyle(KChatMobile.color("sem.icon.brand"))
                    Text(step).font(.token(TextStyles.bodyS.family, size: 14).weight(.semibold)).foregroundStyle(KChatMobile.color("sem.text.primary")).lineLimit(1).fixedSize()
                    Text(title).font(.token(TextStyles.bodyS.family, size: 14)).foregroundStyle(KChatMobile.color("sem.text.primary")).lineLimit(1)
                }
                .frame(height: 20)
                Text(message).font(.token(TextStyles.bodyS.family, size: 14)).foregroundStyle(KChatMobile.color("sem.text.tertiary")).lineLimit(1).frame(height: 20)
                HStack(spacing: 2) {
                    KCLine(text: action, style: TextStyles.captionM, weight: .medium, color: "sem.text.brand")
                    IconView(name: "ic-line-chevron-right", size: 14).foregroundStyle(KChatMobile.color("sem.icon.brand"))
                }
                .padding(.top, 8)
                .modifier(TapEmit(event: events["action"]))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            ZStack {
                Circle().stroke(KChatMobile.color("sem.surface.active"), lineWidth: 3)
                Circle().trim(from: 0, to: min(max(progress, 0), 1))
                    .stroke(KChatMobile.color("sem.surface.brand"), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 33, height: 33)
            .frame(width: 36, height: 36)
            .padding(.top, 4)
        }
        .padding(.top, 12).padding(.horizontal, 14).padding(.bottom, 10)
        .frame(width: 361)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.base-alt")))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(KChatMobile.color("sem.surface.tertiary"), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 6)
        .shadow(color: .black.opacity(0.05), radius: 1)
        .modifier(TapEmit(event: events["tap"]))
    }
}

/// test-component/anouncemen-* (local test components, Community file; the Announcement strip of
/// a community's chat). post (anouncemen-2, 280 x 272): radius 14 on sem.surface.secondary-alt,
/// soft raised shadows; the picture 276 x 136 (radius 12, 2 inside) over a blurred copy of
/// itself; under it 8 / 10 / 12 inside: the time (10, secondary), the text (15 regular secondary,
/// up to four lines) and the reactions slot (Reaction), 12 apart. cover (anouncemen-1.1, 240 x
/// 180): the picture filling the card, a dark fade over the lower 98 with the text in 15 regular
/// white (two lines), a white 30% hairline, then views (eye) and likes (thumb) in 12 regular
/// white and the time at the right. more (anouncemen-3, 180 x 280): sem.surface.active, a 48
/// brand round megaphone, "Explore more from Announcement" in 12 tertiary and a White XS "See
/// all" button. Events tap, seeAll.
struct KCAnnouncementCard: View {
    let type: String
    let image: String?
    let text: String
    let time: String
    let views: String?
    let likes: String?
    let reactions: [ScreenNode]
    let context: RenderContext
    let path: String
    let events: [String: String]

    private func white(_ t: String) -> some View {
        Text(t).font(.token(TextStyles.bodyS.family, size: 12)).foregroundStyle(KChatMobile.color("sem.text.primary-ist")).lineLimit(1)
    }

    var body: some View {
        switch type {
        case "cover":
            ZStack(alignment: .bottomLeading) {
                KCPicture(name: image).frame(width: 240, height: 180).clipped()
                LinearGradient(colors: [.black.opacity(0), .black.opacity(0.7)], startPoint: .top, endPoint: .bottom).frame(height: 98)
                VStack(alignment: .leading, spacing: 6) {
                    Text(text).font(.token(TextStyles.bodyS.family, size: 15)).foregroundStyle(KChatMobile.color("sem.text.primary-ist")).lineLimit(2)
                    Rectangle().fill(Color.white.opacity(0.3)).frame(height: 1)
                    HStack(spacing: 8) {
                        if let views { HStack(spacing: 4) { IconView(name: "ic-solid-eye", size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary-ist")); white(views) } }
                        if let likes { HStack(spacing: 4) { IconView(name: "ic-solid-hand-thumb-up", size: 16).foregroundStyle(KChatMobile.color("sem.icon.primary-ist")); white(likes) } }
                        Spacer(minLength: 0)
                        white(time)
                    }
                }
                .padding(12)
            }
            .frame(width: 240, height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 6, y: 8)
            .modifier(TapEmit(event: events["tap"]))
        case "more":
            VStack(spacing: 16) {
                IconView(name: "ic-solid-megaphone", size: 24).foregroundStyle(KChatMobile.color("sem.icon.primary-ist"))
                    .frame(width: 48, height: 48).background(Circle().fill(KChatMobile.color("sem.surface.brand")))
                VStack(spacing: 8) {
                    Text(text.isEmpty ? "Explore more from\nAnnouncement" : text)
                        .font(.token(TextStyles.bodyS.family, size: 12)).foregroundStyle(KChatMobile.color("sem.text.tertiary")).multilineTextAlignment(.center)
                    Text("See all").font(.token(TextStyles.bodyS.family, size: 12).weight(.medium)).foregroundStyle(KChatMobile.color("sem.text.primary"))
                        .padding(.horizontal, 8).frame(height: 28)
                        .background(Capsule().fill(KChatMobile.color("comp.button.white.fill")))
                        .modifier(TapEmit(event: events["seeAll"]))
                }
            }
            .frame(width: 180, height: 280)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.active")))
        default:
            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    KCPicture(name: image).frame(width: 276, height: 136).blur(radius: 15, opaque: true).clipped()
                    KCPicture(name: image).scaledToFit().frame(height: 136)
                }
                .frame(width: 276, height: 136)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(2)
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(time).font(.token(TextStyles.bodyS.family, size: 10)).foregroundStyle(KChatMobile.color("sem.text.secondary"))
                        Text(text).font(.token(TextStyles.bodyS.family, size: 15)).foregroundStyle(KChatMobile.color("sem.text.secondary"))
                            .lineLimit(4).fixedSize(horizontal: false, vertical: true)
                    }
                    if !reactions.isEmpty {
                        HStack(spacing: 2) { NodeList(nodes: reactions, context: context, path: path + "/reactions") }
                    }
                }
                .padding(.top, 8).padding(.horizontal, 10).padding(.bottom, 12)
                .frame(width: 280, alignment: .leading)
            }
            .frame(width: 280)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(KChatMobile.color("sem.surface.secondary-alt")))
            .shadow(color: .black.opacity(0.05), radius: 6, y: 8)
            .shadow(color: .black.opacity(0.05), radius: 1)
            .modifier(TapEmit(event: events["tap"]))
        }
    }
}
