## Fixing Compounding Rewards Liquidity<br/>with EIP-8148

<!-- .slide: data-background-color="#262626" -->

A talk by *madlabman*

<small>← → to navigate · `?` help · `Esc` overview</small>

---

## Where we're going

- How Ethereum got *compounding* validators
- Why rewards get *stuck* and capital sits idle
- What **EIP-8148** proposes
- How it works under the hood
- What I learned building it

---

## Part 1: How we got compounding validators

<!-- .slide: data-background-color="#1b1b2f" -->

---

## The old world: 32&nbsp;ETH, and only 32&nbsp;ETH

- Every validator capped at *32 ETH*.
- Excess auto-swept, so no compounding.
- More stake? More validators.
- The set grew past **1M validators**.

---

## EIP-7251: raise MAX_EFFECTIVE_BALANCE

- `MIN_ACTIVATION_BALANCE` stays at **32 ETH** (solo-staking lower bound).
- `MAX_EFFECTIVE_BALANCE` rises to **2048 ETH**.
- New `0x02` *compounding* withdrawal credentials.
- Flexible increments (e.g. 40 ETH, not just 32 or 64).

---

## Why this is good for Ethereum

- Big operators *consolidate* into fewer validators.
- Fewer messages and BLS signatures per epoch.
- Smaller `BeaconState`.
- Lighter consensus load, room to grow.

---

## Part 2: The staker's reality

<!-- .slide: data-background-color="#1b1b2f" -->

### Great, we can compound. Now what?

---

## The catch: rewards are locked on the CL

With `0x02`, the automatic sweep only skims balance **above 2048&nbsp;ETH**.

Everything below the cap keeps compounding on the consensus layer, earning
but out of reach until you get there.

---

## A solo staker's only two options

Have more than 32 ETH and want to stake it?

1. Run **many** 32 ETH validators → more keys, more load.
2. Run **one** `0x02` validator toward 2048 ETH → rewards stuck at the cap.

Only real escape today: **manual partial withdrawals**.

---

## 2048&nbsp;ETH is *a lot* of money

- 32 ETH ≈ enough to buy *a car*.
- 64 ETH ≈ *two* cars. Fine.
- 2048 ETH ≈ **64 cars**.

Who parks 64 cars before they're allowed to touch their rewards?

---

## How long until you hit 2048&nbsp;ETH?

At ~2.6% APR, compounding, starting from:

| Start   | Time to reach 2048 ETH |
| ------- | ---------------------- |
| 32 ETH  | ~162 years             |
| 64 ETH  | ~135 years             |
| 128 ETH | ~108 years             |
| 256 ETH | ~81 years              |
| 512 ETH | ~54 years              |
| 1024 ETH| ~27 years              |

---

## "Just do partial withdrawals"

The manual escape hatch:

- **Manual transaction**: gas, tooling, monitoring.
- Shares the **exit queue**: unpredictable delays.
- Tiny, frequent amounts: *unreasonable*.
- Pending withdrawal **blocks a full exit** until it clears.

---

## Part 3: Community staking (Lido CSM)

<!-- .slide: data-background-color="#1b1b2f" -->

### Does pooling dodge the problem?

---

## What CSM is

Lido's **permissionless** staking module for home stakers.

- You run the validators yourself, as a **Node Operator**.
- You put up only a **bond**, a fraction of **32&nbsp;ETH**
- Lido funds the validators with **pooled** ETH.
- Your bond is collateral: it absorbs any penalties.

---

## CSM today: more bond, more 32&nbsp;ETH validators

- More bond → more validators.
- Each one a `0x01` **32 ETH** validator.
- More keys, same network pressure.

---

## Coming: a `0x02` CSM module

<small>Planned, not live yet.</small>

- One validator toward **2048&nbsp;ETH**: fewer keys, better capital efficiency.
- **But** the bond must secure the whole validator: large, coarse steps.
- Stakers boxed in again. **Back to square one.**

---

## Part 4: EIP-8148

<!-- .slide: data-background-color="#1b1b2f" -->

### One opt-in knob that fixes both

---

## The idea: a custom sweep threshold

Let a `0x02` validator choose *its own* sweep threshold instead of the
hard-coded 2048 ETH.

> Sweep everything above **X ETH** to my withdrawal address,
> automatically, forever.

- Fully **optional**; defaults are unchanged.
- No manual tx per harvest, no exit queue.

---

## The rules

- Multiple of **1 ETH** (`EFFECTIVE_BALANCE_INCREMENT`), from **32** to **2048**.
- Can be set **at or above the current balance**.
- Can even be baked in **at deposit time** (encoded in `0x02` credentials).

---

## What it unlocks

**Solo stakers**
- Auto-harvest rewards at your own cap, gas-free.

**Community stakers (CSM)**
- A custom cap enables finer sizing and flexible bond.

---

## Part 5: How it works

<!-- .slide: data-background-color="#1b1b2f" -->

---

## Request flow

Three steps, across both layers. Press ↓ to walk through them.

--

### 1. On the execution layer

- Call the predeploy with your validator pubkey + threshold, and pay the fee.
- It's queued in the system contract's own storage.

--

### 2. At the end of every block

- A system call drains the queue (up to 16 requests).
- Dequeued requests are appended to the block's EIP-7685 requests list.

--

### 3. On the consensus layer

- Each *valid* request sets `validator_sweep_thresholds` in `BeaconState`, immediately.
- From then on, the automatic sweep uses *your* threshold.

---

## From the user's side

- Read the current **fee** first (call the predeploy with empty calldata).
- Send the request: pubkey + threshold, with the fee as `value`.
- Fee floats with demand (`fake_exponential`); overpay is **not** refunded.

---

## Design choices worth knowing

Press ↓ for the rationale behind each decision.

--

### Stored in `BeaconState`, not `Validator`

A new `validator_sweep_thresholds` mapping holds each validator's threshold.

--

### Applied immediately on the CL

Unlike partial withdrawals, threshold requests aren't queued on the consensus
layer; they're processed as soon as they're dequeued from the EL.

--

### At or above current balance

You set the threshold at or above your current balance, so setting it can never
trigger an instant payout. To go lower, partial-withdraw down first.

---

## Part 6: Wrap-up

<!-- .slide: data-background-color="#1b1b2f" -->

---

## Why EIP-8148 is good

- Fixes `0x02` reward **liquidity**.
- One knob for **solo** stakers and **pools**.
- **Opt-in**, defaults untouched.
- Removes a reason to avoid compounding.
- More `0x02` → smaller set → healthier Ethereum.

---

## What I learned building this

- If you see a way to improve Ethereum, **you can**, and people listen.
- The consensus specs are *hard*, but remarkably well-organized.
- Good EIPs mostly **reuse** proven patterns (7002 → 7251 → 8148).

---

## Thanks

Questions?

<div class="qr">
  <figure>
    <img src="assets/qr/eip.svg" alt="EIP-8148">
    <figcaption><small>EIP-8148</small></figcaption>
  </figure>
  <figure>
    <img src="assets/qr/discussion.svg" alt="Discussion">
    <figcaption><small>Discussion</small></figcaption>
  </figure>
  <figure>
    <img src="assets/qr/slides.svg" alt="Slides">
    <figcaption><small>These slides</small></figcaption>
  </figure>
</div>
