module destruct_shared::destruct_shared;

use sui::coin::TreasuryCap;
use sui::coin;

public struct DESTRUCT_SHARED has drop {}

public struct State has key {
    id: UID,
    treasury_cap: TreasuryCap<DESTRUCT_SHARED>
}

fun init(otw: DESTRUCT_SHARED, ctx: &mut TxContext) {
    let (treasury_cap, metadata) = 
        coin::create_currency(otw, 6, b"TCOIN", b"TCOIN", b"TCOIN", option::none(), ctx);
    let state = State {
        id: object::new(ctx),
        treasury_cap
    };
    transfer::share_object(state);
    transfer::public_freeze_object(metadata);
}

public fun destruct_state(state: State, ctx: &mut TxContext) {
    let State {id, treasury_cap} = state;
    id.delete();

    transfer::public_transfer(treasury_cap, ctx.sender());
}
