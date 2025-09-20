# SocialPlanner

SocialPlanner is a collaborative voting platform for community event organization and venue selection built on the Stacks blockchain. This smart contract enables communities to democratically organize events by allowing users to create events, propose venues, and vote on their preferred options.

## Features

- **Event Creation**: Users can create events with titles, descriptions, and voting deadlines
- **Venue Proposals**: Community members can propose venues for events with detailed information
- **Democratic Voting**: Users can vote for their preferred venue for each event
- **Vote Management**: Users can change their votes before the voting deadline
- **Event Administration**: Event organizers can close events when needed
- **Transparent Results**: All votes and proposals are recorded on-chain for transparency

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SocialPlanner
```

2. Navigate to the contract directory:
```bash
cd SocialPlanner_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Contract Functions

### Public Functions

#### `create-event`
Creates a new event for community voting.

**Parameters:**
- `title` (string-ascii 100): Event title
- `description` (string-ascii 500): Event description
- `voting-deadline` (uint): Block height when voting closes

**Returns:** Event ID on success

**Example:**
```clarity
(contract-call? .SocialPlanner create-event
  "Summer BBQ"
  "Annual community barbecue event"
  u1000)
```

#### `propose-venue`
Proposes a venue for an existing event.

**Parameters:**
- `event-id` (uint): ID of the target event
- `name` (string-ascii 100): Venue name
- `description` (string-ascii 300): Venue description
- `location` (string-ascii 200): Venue location

**Returns:** Venue ID on success

**Example:**
```clarity
(contract-call? .SocialPlanner propose-venue
  u1
  "Central Park"
  "Large open space with BBQ facilities"
  "123 Park Avenue, NYC")
```

#### `vote-for-venue`
Casts a vote for a specific venue.

**Parameters:**
- `event-id` (uint): ID of the event
- `venue-id` (uint): ID of the venue to vote for

**Returns:** Boolean indicating success

**Example:**
```clarity
(contract-call? .SocialPlanner vote-for-venue u1 u1)
```

#### `change-vote`
Changes an existing vote to a different venue.

**Parameters:**
- `event-id` (uint): ID of the event
- `new-venue-id` (uint): ID of the new venue to vote for

**Returns:** Boolean indicating success

#### `close-event`
Closes an event (organizer only).

**Parameters:**
- `event-id` (uint): ID of the event to close

**Returns:** Boolean indicating success

### Read-Only Functions

#### `get-event`
Retrieves event details by ID.

#### `get-venue`
Retrieves venue details by ID.

#### `get-user-vote`
Gets a user's vote for a specific event.

#### `has-voted-for-venue`
Checks if a user voted for a specific venue.

#### `get-event-counter`
Returns the current event ID counter.

#### `get-venue-counter`
Returns the current venue ID counter.

#### `is-voting-open`
Checks if voting is still open for an event.

## Data Structures

### Event Structure
```clarity
{
  title: (string-ascii 100),
  description: (string-ascii 500),
  organizer: principal,
  voting-deadline: uint,
  is-active: bool,
  created-at: uint
}
```

### Venue Structure
```clarity
{
  event-id: uint,
  name: (string-ascii 100),
  description: (string-ascii 300),
  location: (string-ascii 200),
  proposer: principal,
  vote-count: uint,
  created-at: uint
}
```

## Error Codes

- `ERR-NOT-FOUND` (404): Resource not found
- `ERR-UNAUTHORIZED` (401): Unauthorized access
- `ERR-ALREADY-EXISTS` (409): Resource already exists
- `ERR-INVALID-INPUT` (400): Invalid input parameters
- `ERR-VOTING-CLOSED` (403): Voting period has ended
- `ERR-ALREADY-VOTED` (402): User has already voted

## Usage Examples

### Creating an Event and Voting Process

1. **Create an Event:**
```clarity
(contract-call? .SocialPlanner create-event
  "Community Meetup"
  "Monthly community gathering"
  u2000)
```

2. **Propose Venues:**
```clarity
(contract-call? .SocialPlanner propose-venue
  u1
  "Coffee Shop Downtown"
  "Cozy atmosphere with good coffee"
  "456 Main St")

(contract-call? .SocialPlanner propose-venue
  u1
  "Community Center"
  "Large space with A/V equipment"
  "789 Center Rd")
```

3. **Vote for Preferred Venue:**
```clarity
(contract-call? .SocialPlanner vote-for-venue u1 u1)
```

4. **Check Voting Status:**
```clarity
(contract-call? .SocialPlanner is-voting-open u1)
```

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .SocialPlanner create-event "Test Event" "Testing" u100)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --network testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --network mainnet
```

## Security Considerations

### Access Control
- Only event organizers can close their events
- Users can only vote once per event (but can change their vote)
- All functions validate input parameters and event states

### Validation Checks
- Events must have valid titles and future deadlines
- Venues must have names and locations
- Voting is only allowed before the deadline
- Users cannot vote for venues that don't belong to the event

### Best Practices
- All user inputs are validated for length and content
- State changes are atomic and properly handled
- Error codes provide clear feedback for failed operations
- Block height is used for time-based validations

## Testing

Run the test suite:
```bash
npm test
```

Generate coverage report:
```bash
npm run test:report
```

Watch for changes:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.