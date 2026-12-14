# OCC-1 YourCoin

An experimental Sui Move prototype for single-use game tokens with object identity and a usage record. Originally developed by [SongYeongEng](https://github.com/SongYeongEng) at Sui HackerHouse 2025.

## Status and scope

Research prototype, not a registered standard, audited currency, or production payment system. The current version is permissionless: anyone can create tokens, and the action string is caller-provided. An unspent token is therefore not proof of authorized issuance, payment, or participation. Integrators must implement trusted issuance and application-specific authorization before relying on it. No network deployment is claimed.

## Local development

Install a current Sui CLI with the Move 2024 package manager (see [official Sui installation documentation](https://docs.sui.io/guides/developer/getting-started/sui-install)).

```sh
git clone https://github.com/occ-protocol/occ1-yourcoin.git
cd occ1-yourcoin
sui --version
sui move build
sui move test
```

## Object lifecycle

- `create(ctx): YourCoin`: creates an unspent token; the caller must use or destroy the returned object.
- `mint(recipient, ctx)`: creates and transfers a token without returning the consumed object.
- `spend(&mut coin, action)`: records one action and marks the object spent; repeated spending aborts.
- `is_valid(&coin)`: checks whether a token is unspent, not whether it was issued by a trusted party.
- `history(&coin)`: exposes the caller-provided usage record.
- `burn(coin, ctx)`: destructures the token and deletes its UID.

The test cases cover initial state, single-use transition and repeated-use rejection. Build and test status must be confirmed against the installed Sui CLI before merging or deployment.

## Next steps

- Verify compilation and unit tests on a documented CLI version.
- Add scenario tests for recipient ownership and transaction boundaries.
- Design a capability-based issuer with explicit trust boundaries before use in real games.
- Provide a minimal game gate integration example.

See [SECURITY.md](SECURITY.md) for limitations and reporting. MIT licensed.
