## Why?

This addon fixes a small but annoying issue with the interaction between the **Jackal**, **Sidekick**, and the **Traitor team voice chat** in TTT2.

Normally, if a Jackal converts a Traitor into a Sidekick, that player is moved from the Traitor team to the Jackal team. As a result, they instantly lose access to the Traitor team voice chat and gain access to the Jackal team voice chat.

This creates an unintended information leak, as the former Traitor notices that he can no longer hear his old teammate when he uses team voice chat and vice versa. Thus, the Traitor immediately knows that the player has changed teams.

This reveals hidden game information that players would normally not have access to.

## What does this addon do?

Players who were converted from the Traitor team into the Jackal team will remain connected to both voice channels.

This means they can:

- Hear their new Jackal teammates.
- Hear their former Traitor teammates.
- Talk to both groups through team voice chat.

As a result, former Traitor teammates can no longer determine that a player has been converted simply by testing the team voice chat.

## Compatibility Warning

**This addon overrides a core TTT2 function!**

Because of this:

- It may conflict with other addons that modify TTT2 voice chat behavior.
- Future TTT2 updates could change the underlying implementation and break this addon.
- Compatibility with other is not guaranteed.