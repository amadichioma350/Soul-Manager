# ReiEnginencarnation 

A sophisticated blockchain platform for creating, evolving, and managing digital soul entities through multiple incarnation cycles on the Stacks blockchain. This smart contract enables users to nurture digital souls through various forms of existence across different realms with karma-based evolution mechanics.

## Overview

The Reincarnation Engine provides a comprehensive system for digital soul management, featuring:

- **Soul Creation & Management**: Create and manage digital soul entities with unique characteristics
- **Karma-Based Evolution**: Souls evolve based on accumulated karma points
- **Multiple Incarnation Forms**: Souls can transform into different forms (Human, Beast, Plant, Spirit, Machine)
- **Interdimensional Travel**: Souls can exist across various realms (Physical, Digital, Astral, Void)
- **Relationship Mapping**: Establish connections between different soul entities
- **Comprehensive Tracking**: Complete lifecycle and transaction history

## Core Features

### Soul States
- **Active**: Soul is operational and can perform actions
- **Dormant**: Soul is inactive but preserved
- **Evolving**: Soul is in transition between forms
- **Bound**: Soul is bound to an external contract

### Incarnation Forms
1. **Human** (form-human): Basic human form
2. **Beast** (form-beast): Animal incarnation
3. **Plant** (form-plant): Plant-based existence
4. **Spirit** (form-spirit): Ethereal form (requires 3x karma cost)
5. **Machine** (form-machine): Digital/mechanical form (requires 2x karma cost)

### Dimensional Realms
1. **Physical**: Traditional physical realm
2. **Digital**: Digital/virtual existence
3. **Astral**: Spiritual/ethereal plane
4. **Void**: Empty/transitional space

## Contract Functions

### Core Operations

#### `create-new-soul(soul-description)`
Creates a new digital soul entity.
- **Parameters**: `soul-description` (string-ascii 256) - Description of the soul
- **Returns**: Soul ID (uint)
- **Initial State**: Human form in Physical realm with 100 spiritual power

#### `evolve-soul-to-new-form(soul-id, target-form, destination-realm)`
Evolves a soul to a new incarnation form and realm.
- **Parameters**: 
  - `soul-id` (uint) - ID of the soul to evolve
  - `target-form` (uint) - Target form type (1-5)
  - `destination-realm` (uint) - Target realm (1-4)
- **Requirements**: Sufficient karma, cooldown period elapsed, soul not bound
- **Cooldown**: 144 blocks (~24 hours)

#### `add-karma-to-soul(soul-id, karma-amount, karma-reason)`
Adds karma points to a soul entity.
- **Parameters**:
  - `soul-id` (uint) - Target soul ID
  - `karma-amount` (int) - Karma points to add
  - `karma-reason` (string-ascii 128) - Reason for karma addition

#### `transfer-soul-ownership(soul-id, new-owner)`
Transfers ownership of a soul to another principal.
- **Parameters**:
  - `soul-id` (uint) - Soul to transfer
  - `new-owner` (principal) - New owner address
- **Requirements**: Current owner must initiate, soul cannot be bound

### Contract Binding

#### `bind-soul-to-external-contract(soul-id, contract-address)`
Binds a soul to an external smart contract.
- **Effect**: Soul enters bound state and cannot be transferred or evolved

#### `release-soul-from-contract-binding(soul-id)`
Releases a soul from contract binding.
- **Effect**: Returns soul to active state

### Relationship Management

#### `create-soul-relationship(primary-soul-id, secondary-soul-id, relationship-type)`
Establishes a relationship between two souls.
- **Parameters**:
  - `primary-soul-id` (uint) - First soul
  - `secondary-soul-id` (uint) - Second soul
  - `relationship-type` (uint) - Type of relationship (1-10)

## Query Functions

### Soul Information
- `get-soul-information(soul-id)` - Returns complete soul data
- `get-incarnation-details(soul-id, incarnation-number)` - Returns specific incarnation details
- `check-evolution-readiness(soul-id, target-form)` - Checks if soul can evolve

### Transaction History
- `get-karma-transaction-info(soul-id, transaction-id)` - Returns karma transaction details
- `get-relationship-info(primary-id, secondary-id)` - Returns relationship information

### Collections & Statistics
- `get-owner-soul-collection(owner)` - Returns all souls owned by an address
- `get-system-stats()` - Returns system-wide statistics
- `get-system-event-info(event-id)` - Returns system event details

## Karma Economics

### Evolution Costs
- **Human/Beast/Plant**: 100 karma (base cost)
- **Machine**: 200 karma (2x multiplier)
- **Spirit**: 300 karma (3x multiplier)

### Karma Sources
- Manual addition via `add-karma-to-soul`
- Administrative adjustments
- Future integration with external contracts

## Administrative Functions

### System Management
- `set-maintenance-mode(is-maintenance-active)` - Enable/disable maintenance mode
- `update-evolution-fee(new-fee-amount)` - Update system fees
- `admin-adjust-soul-karma(soul-id, karma-adjustment, adjustment-reason)` - Administrative karma adjustments

## Error Codes

- `ERR-UNAUTHORIZED-ACCESS` (100): Insufficient permissions
- `ERR-SOUL-NOT-FOUND` (101): Soul ID does not exist
- `ERR-ENTITY-ALREADY-EXISTS` (102): Entity already exists
- `ERR-INSUFFICIENT-KARMA` (103): Not enough karma for operation
- `ERR-INVALID-FORM-TYPE` (104): Invalid incarnation form
- `ERR-EVOLUTION-ON-COOLDOWN` (105): Evolution cooldown active
- `ERR-INVALID-AMOUNT` (106): Invalid amount specified
- `ERR-SOUL-IS-BOUND` (107): Soul is bound to contract
- `ERR-INVALID-REALM` (108): Invalid realm specified
- `ERR-INVALID-PARAMETERS` (109): Invalid function parameters

## Usage Examples

### Creating a New Soul
```clarity
(create-new-soul "A mystical soul seeking enlightenment")
```

### Evolving to Spirit Form
```clarity
;; First check readiness
(check-evolution-readiness u1 u4) ;; Soul ID 1, Spirit form

;; If ready, evolve
(evolve-soul-to-new-form u1 u4 u3) ;; Soul ID 1, Spirit form, Astral realm
```

### Adding Karma
```clarity
(add-karma-to-soul u1 50 "Completed meditation quest")
```

### Establishing Soul Relationships
```clarity
(create-soul-relationship u1 u2 u1) ;; Connect souls 1 and 2 with relationship type 1
```

## Data Structures

### Soul Registry
Each soul contains:
- Owner address
- Birth block height
- Current form and realm
- Total incarnations
- Karma balance
- Lifecycle state
- Last evolution block
- Spiritual power level
- Contract binding status
- Entity description

### Incarnation Records
Historical tracking of each incarnation:
- Form type and realm location
- Start and end block heights
- Karma earned in this life
- Achievements unlocked
- Life experiences

## Security Features

- Owner-only operations for soul management
- Maintenance mode for system updates
- Input validation on all parameters
- Comprehensive event logging
- Administrative override capabilities

## Integration

The contract is designed to integrate with external smart contracts through the soul binding mechanism. Bound souls can be managed by other contracts while maintaining their core identity and history in the Reincarnation Engine.