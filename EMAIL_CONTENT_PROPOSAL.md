# EMAIL_CONTENT_PROPOSAL.md

**Version:** v0.1, 2026-11-20. **Status:** CONTENT PROPOSAL for owner review. Nothing is built. Wording is a first professional draft in English with a Bangla version of each block; the owner may edit any sentence.

## 1. Decisions applied
- Languages: English and Bangla (owner decision). **Proposed delivery: one bilingual email**, English block first, Bangla block second, separated by a clear divider. Reason: the registration form has no language field, so we cannot choose a language per person. (Alternative: two separate emails; not recommended, it doubles the volume.)
- Tone: professional, friendly, short sentences, no jargon.
- Baseline build: **only the registration confirmation**. Reminder and follow-up are proposals; Member 3 decides when to send them.
- Only data that exists today is used (no venue, organizer, reply-to, cancel link, no "feedback link"). No promise is made that the system cannot keep.
- A follow-up never claims the person **attended** (attendance is not recorded).

## 2. Variables (from the stored event payload only)

| Variable | Source | Formatting rule |
|---|---|---|
| `recipient_name` | `user.name` | Inserted as is (Bangla safe) |
| `attendee_name` | `registration.attendee_name` | Optional line, shown only if present |
| `event_name` | `event.name` | As is |
| `date_en` / `date_bn` | `event.date` | English: `15 December 2026`. Bangla: month name and Bangla digits, e.g. `১৫ ডিসেম্বর ২০২৬` (fixed lookup table, deterministic) |
| `time_en` / `time_bn` | `event.time` | 24-hour `10:00`; Bangla digits `১০:০০` |
| `tz_label` | `event.timezone` | `Asia/Dhaka` → "Bangladesh Time" / "বাংলাদেশ সময়"; any other zone is printed as its IANA name |
| `seats_en` / `seats_bn` | `registration.ticket_count` | `1 seat`, `N seats` / `N-টি আসন` in Bangla digits (e.g. `২টি আসন`) |
| `reference_id` | `submission_id` | Shown as "Reference" |

Rules: HTML body escapes every inserted value; plain-text body does not; subject is plain text with no line breaks; no tracking pixels, no remote images or fonts; sender name and address are **Member 3's** configuration.

## 3. Template 1: registration confirmation (`registration_confirmation`, v1.0) **[baseline build]**

**Subject:** `You're registered: {event_name} | নিবন্ধন সম্পন্ন: {event_name}`

**English block**
```
Hello {recipient_name},

Thank you for registering. Your seat is confirmed.

Event:        {event_name}
Date & time:  {date_en}, {time_en} ({tz_label})
Seats:        {seats_en}
[Registered for: {attendee_name}]
Reference:    {reference_id}

Please keep this email for your records.

Kind regards,
The Event Team
```

**Bangla block**
```
প্রিয় {recipient_name},

নিবন্ধন করার জন্য ধন্যবাদ। আপনার আসন নিশ্চিত করা হয়েছে।

অনুষ্ঠান:      {event_name}
তারিখ ও সময়:  {date_bn}, {time_bn} ({tz_label_bn})
আসন সংখ্যা:   {seats_bn}
[নিবন্ধিত ব্যক্তি: {attendee_name}]
রেফারেন্স:      {reference_id}

অনুগ্রহ করে এই ইমেইলটি সংরক্ষণ করে রাখুন।

শুভেচ্ছান্তে,
ইভেন্ট টিম
```
`[...]` lines appear only when `attendee_name` exists.

**Rendered example (synthetic data: "Rahim Uddin", Demo Workshop, 2 seats)**
```
Hello Rahim Uddin,
Thank you for registering. Your seat is confirmed.
Event:        Demo Workshop
Date & time:  15 December 2026, 10:00 (Bangladesh Time)
Seats:        2 seats
Reference:    <submission_id>
---
প্রিয় Rahim Uddin,
নিবন্ধন করার জন্য ধন্যবাদ। আপনার আসন নিশ্চিত করা হয়েছে।
অনুষ্ঠান:      Demo Workshop
তারিখ ও সময়:  ১৫ ডিসেম্বর ২০২৬, ১০:০০ (বাংলাদেশ সময়)
আসন সংখ্যা:   ২টি আসন
```

**HTML layout rules:** one column, max width 600 px, inline CSS only, system font stack that includes a Bengali font (`'Noto Sans Bengali'`, `'Segoe UI'`, Arial, sans-serif), the details as a simple two-column table, a thin divider between the English and Bangla blocks, readable in light and dark mode, `lang` set per block (`en`, `bn`). Plain-text body is always produced as the fallback.

## 4. Template 2: reminder (`registration_reminder_24h`, v1.0) **[proposal, not built]**

Suggested timing (Member 3 decides): about 24 hours before `starts_at_utc`.

**Subject:** `Reminder: {event_name} on {date_en} | অনুস্মারক: {event_name}, {date_bn}`

**English block**
```
Hello {recipient_name},

This is a friendly reminder that you are registered for {event_name}.

Date & time:  {date_en}, {time_en} ({tz_label})
Seats:        {seats_en}
Reference:    {reference_id}

We look forward to seeing you.

Kind regards,
The Event Team
```

**Bangla block**
```
প্রিয় {recipient_name},

এটি একটি বন্ধুত্বপূর্ণ অনুস্মারক যে আপনি {event_name} অনুষ্ঠানের জন্য নিবন্ধিত আছেন।

তারিখ ও সময়:  {date_bn}, {time_bn} ({tz_label_bn})
আসন সংখ্যা:   {seats_bn}
রেফারেন্স:      {reference_id}

আপনার সঙ্গে দেখা হবে, এই আশা করছি।

শুভেচ্ছান্তে,
ইভেন্ট টিম
```

## 5. Template 3: follow-up (`registration_followup`, v1.0) **[proposal, not built]**

Suggested timing (Member 3 decides): after the event end. Wording is neutral because attendance is unknown.

**Subject:** `Thank you: {event_name} | ধন্যবাদ: {event_name}`

**English block**
```
Hello {recipient_name},

Thank you for registering for {event_name} on {date_en}.
We appreciate your interest and hope the event was valuable to you.

Your feedback helps us improve future events.
[Feedback: {feedback_link}]   (only if a link is configured later)

Kind regards,
The Event Team
```

**Bangla block**
```
প্রিয় {recipient_name},

{date_bn} তারিখের {event_name} অনুষ্ঠানে নিবন্ধন করার জন্য ধন্যবাদ।
আপনার আগ্রহের জন্য আমরা কৃতজ্ঞ এবং আশা করি অনুষ্ঠানটি আপনার কাজে লেগেছে।

আপনার মতামত ভবিষ্যতের অনুষ্ঠান আরও ভালো করতে আমাদের সাহায্য করে।
[মতামত: {feedback_link}]   (শুধু পরে কোনো লিংক ঠিক হলে)

শুভেচ্ছান্তে,
ইভেন্ট টিম
```

## 6. Open points for the owner
1. Confirm **one bilingual email** (recommended) versus two emails.
2. Sender signature: "The Event Team / ইভেন্ট টিম" is a placeholder. Use another name?
3. Bangla review: please have a Bangla speaker read sections 3 to 5 once; automatic checks cannot judge tone.
4. Reminder and follow-up are content only. Building them needs: a trigger from Member 3 (or pre-generation using `send_not_before`), and a decision on timing. Not part of today's baseline unless time remains.
5. Optional later: venue, organizer, reply-to, feedback link need new event data (E-5, not approved).

## 7. Tests for content (to be run later; none run yet)
Plain English name; Bangla name; name with `<b>`, `&`, quotes (must be escaped in HTML, plain in text); with and without attendee; 1 seat and several seats; very long event name (subject length rule); date/month and digit conversion for all 12 months; unknown time zone printed as IANA name; no leftover `{...}` placeholders; subject has no line break.
