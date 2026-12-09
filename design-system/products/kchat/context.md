# KChat: what it is

A one-page brief for anyone designing KChat screens: what the product is and how it is meant to work. It holds no plans, dates or scope decisions; those live with the product team. Drafted 2026-12-09 from the KChat Core Mobile screens; the product team should correct it.

---

## In one line

**KChat is a private messenger for people and their communities: chats, groups, communities and calls, end-to-end encrypted.**

## Where things are

The app has four tabs in a floating bottom bar: **Activities**, **Communities**, **Chats** and **You** (the user's picture, with a red dot when something needs attention).

| Area | What the user gets |
|---|---|
| **Chats** | One-to-one and group chats. Messages, replies in threads, emoji reactions, @mentions, pinned and muted chats, unread counts. |
| **Chat info** | Media, files and links; contact details; disappearing chats (a timer, Off by default); screen protection (screenshots blocked unless the other person agrees); report, block and delete. |
| **Communities** | A community has its own picture, members (private or public, approval to join), an announcement channel, groups members can join, a social feed and gatherings (sport meetups with a date and place). Owners invite people, accept join requests and manage groups and gatherings. A switcher at the top moves between communities. |
| **Activities** | What happened to the user: threads they follow, mentions (grouped when there are many), reactions to their messages, and invites. Filters: All, Thread, Mention. |
| **Calls** | Voice and video calls from a chat, with end call, video and voice-only controls. |

## What it stands for

- **Private by default.** Chats and calls are end-to-end encrypted, and the screens say so ("Your messages are end-to-end encrypted", "End-to-end Encrypted" on calls).
- **The user decides what stays.** Disappearing messages, auto-delete and screen protection are settings in each chat; a change is announced in the chat as a grey notice ("You set messages to auto-delete after 3 months").

## How the screens look

- iOS, iPhone 16 size (393 x 852). Light mode.
- Floating, round controls: white pill buttons with soft shadows over the content, a floating bottom bar and a floating message bar.
- Brand colour: KChat purple (sem.surface.brand). Received messages are white bubbles, sent ones pale purple.
- Screen titles in subheading-m semibold (20); lists of settings are white rounded groups on a grey or tinted page.
- Components come from the KChat Mobile library (`design-system/systems/kchat-mobile`), not from Headless.
