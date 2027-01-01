# Prompt 03.6 — challengeInvites

[Prompt 03](../README.md) · ← [challengeParticipants](05-challengeparticipants.md) · [dailyCheckIns](07-dailycheckins.md) →

```text
6) challengeInvites
   - read: davet eden veya davetli.
   - create: düello sahibi, düello draft/pending, inviterId == uid, inviteeId != uid ve var
     olan bir kullanıcı, status == 'pending'. role == 'moderator' ise
     inviteeId == challenge.moderatorId.
   - update: davetli, pending→accepted/declined, düello hâlâ draft/pending.
   - delete: düello sahibi.
```
