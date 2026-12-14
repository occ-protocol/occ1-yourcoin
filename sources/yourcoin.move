// OCC-1 experimental object-centric token prototype.
module occ1::yourcoin;

use std::string::String;

const EAlreadySpent: u64 = 0;

public struct YourCoin has key {
    id: UID,
    spent: bool,
    history: vector<String>,
}

/// Create an unspent token. Issuance is intentionally permissionless.
public fun create(ctx: &mut TxContext): YourCoin {
    YourCoin { id: object::new(ctx), spent: false, history: vector[] }
}

/// Create and transfer an unspent token; ownership is consumed by transfer.
public fun mint(recipient: address, ctx: &mut TxContext) {
    transfer::transfer(create(ctx), recipient);
}

/// Record a single use. A second use aborts.
public fun spend(coin: &mut YourCoin, action: String) {
    assert!(!coin.spent, EAlreadySpent);
    coin.spent = true;
    vector::push_back(&mut coin.history, action);
}

public fun is_valid(coin: &YourCoin): bool {
    !coin.spent
}

public fun history(coin: &YourCoin): &vector<String> {
    &coin.history
}

/// Destroy the object and its ID explicitly.
public fun burn(coin: YourCoin, _ctx: &mut TxContext) {
    let YourCoin { id, spent: _, history: _ } = coin;
    object::delete(id);
}

#[test]
fun new_token_is_unspent() {
    let mut ctx = tx_context::dummy();
    let coin = create(&mut ctx);
    assert!(is_valid(&coin), 1);
    assert!(vector::length(history(&coin)) == 0, 2);
    burn(coin, &mut ctx);
}

#[test]
fun spend_records_action_and_invalidates() {
    let mut ctx = tx_context::dummy();
    let mut coin = create(&mut ctx);
    spend(&mut coin, std::string::utf8(b"gate"));
    assert!(!is_valid(&coin), 1);
    assert!(vector::length(history(&coin)) == 1, 2);
    assert!(*vector::borrow(history(&coin), 0) == std::string::utf8(b"gate"), 3);
    burn(coin, &mut ctx);
}

#[test, expected_failure(abort_code = EAlreadySpent)]
fun double_spend_aborts() {
    let mut ctx = tx_context::dummy();
    let mut coin = create(&mut ctx);
    spend(&mut coin, std::string::utf8(b"first"));
    spend(&mut coin, std::string::utf8(b"second"));
    burn(coin, &mut ctx);
}
