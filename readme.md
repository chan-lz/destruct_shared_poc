# Shared Object Destruction and Asset Recovery on Sui

## Overview

This example demonstrates an important concept in Sui Move: **objects owned by shared objects can be recovered when the shared object is properly destroyed**. This proves that assets stored within shared objects are not permanently locked and can be reclaimed through proper destruction patterns.

## Key Concept

In Sui, shared objects are accessible by all transactions, but objects owned by shared objects are typically inaccessible directly. However, by implementing a destruction function, we can:
1. Destroy the shared object
2. Extract and recover the owned objects within it
3. Transfer those objects back to a user address

## The Example Contract

The `destruct_shared` module demonstrates this pattern:

- **`State` struct**: A shared object that contains a `TreasuryCap` (an owned object)
- **`init` function**: Creates the shared `State` object containing the `TreasuryCap`
- **`destruct_state` function**: Destroys the shared object and recovers the `TreasuryCap` to the sender

## Step-by-Step Instructions

### Prerequisites
- Sui CLI installed and configured
- Active Sui network connection (testnet/devnet/localnet)

### Step 1: Publish the Contract

Deploy the smart contract to the Sui network:

```bash
sui client publish
```

This will:
- Build and deploy the `destruct_shared` module
- Create a shared `State` object containing the `TreasuryCap`
- Return the package ID and shared object ID

**Important IDs to note from the output:**
- **Package ID**: Look for "PackageID" in the Published Objects section (e.g., `0xf82a08dc7902da7e2f87d31b113b577864c420e6ba16ba5be1262a07cae23bcb`)
- **Shared State Object ID**: Look for the object with type `destruct_shared::State` in Created Objects (e.g., `0x375e638809fe8ca81658c714a25c196d983516f80a5371046ccc432893771079`)

### Step 2: Destroy the Shared Object and Recover Assets

Call the `destruct_state` function to destroy the shared object and recover the `TreasuryCap`:

```bash
sui client call \
    --package <PACKAGE_ID> \
    --module destruct_shared \
    --function destruct_state \
    --args <SHARED_STATE_OBJECT_ID>
```

Replace:
- `<PACKAGE_ID>` with your deployed package ID
- `<SHARED_STATE_OBJECT_ID>` with the shared State object ID

Example:
```bash
sui client call \
    --package 0xf82a08dc7902da7e2f87d31b113b577864c420e6ba16ba5be1262a07cae23bcb \
    --module destruct_shared \
    --function destruct_state \
    --args 0x375e638809fe8ca81658c714a25c196d983516f80a5371046ccc432893771079
```

This transaction will:
- Delete the shared `State` object
- Unwrap and transfer the `TreasuryCap` to the transaction sender

### Step 3: Verify Asset Recovery

Check your owned objects to confirm the `TreasuryCap` was successfully recovered:

```bash
sui client objects
```

You should see:
- The `TreasuryCap` object now owned by your address
- The shared `State` object no longer exists

## What This Proves

1. **Assets aren't permanently locked**: Objects owned by shared objects can be recovered through proper destruction mechanisms
2. **Controlled access**: Only through the module's functions can these assets be accessed, maintaining security
3. **Design flexibility**: Developers can implement recovery mechanisms for assets stored in shared objects

## Technical Details

### The Destruction Pattern

```move
public fun destruct_state(state: State, ctx: &mut TxContext) {
    // Destructure the shared object
    let State {id, treasury_cap} = state;
    
    // Delete the object's UID
    id.delete();
    
    // Transfer the recovered asset to the sender
    transfer::public_transfer(treasury_cap, ctx.sender());
}
```

### Key Points
- The shared object must be passed by value (consumed) to the destruction function
- All fields must be properly handled (destructured)
- The UID must be explicitly deleted
- Owned objects can then be transferred normally

## Security Considerations

- Only implement destruction functions when appropriate for your use case
- Consider access control mechanisms to restrict who can destroy shared objects
- Ensure all assets are properly handled during destruction to avoid losing them

## Conclusion

This example demonstrates that Sui's object model is flexible enough to allow recovery of assets from shared objects when needed, while still maintaining the security and access control benefits of the shared object pattern.
