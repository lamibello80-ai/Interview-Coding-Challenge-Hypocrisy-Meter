## Summary

This PR adds two Clarity smart contracts that satirically track and measure the disconnect between technical interview assessments and actual job requirements. The contracts provide a transparent, immutable record of interview hypocrisy on the Stacks blockchain.

## Contracts Added

### 1. leetcode-hard-vs-actual-job-relevance.clar (266 lines)

Tracks the correlation between algorithmic interview questions and daily job responsibilities.

**Key Features:**
- Records interview challenges with complexity ratings
- Maps interview questions to actual job tasks
- Calculates hypocrisy scores based on complexity mismatch
- Maintains company statistics and reporter contributions
- Tracks global correlation coefficient (defaults to r = 0.0)

**Public Functions:**
- `record-challenge` - Submit new interview/job mismatch data
- `verify-challenge` - Owner verification of submissions
- `update-correlation` - Update global correlation coefficient

**Read-Only Functions:**
- `get-challenge` - Retrieve challenge details
- `get-company-stats` - Company-level statistics
- `get-reporter-stats` - Reporter contribution tracking
- `calculate-hypocrisy-score` - Compute mismatch score
- `get-average-hypocrisy` - Global average score

### 2. whiteboard-coding-cringe-factor.clar (365 lines)

Measures the impracticality and awkwardness of whiteboard coding interviews.

**Key Features:**
- Records whiteboard interview sessions
- Tracks whether interviewers can solve their own questions
- Monitors Google usage by interviewers
- Calculates "cringe factor" based on multiple parameters
- Maintains interviewer performance statistics
- Tracks company whiteboard culture metrics

**Public Functions:**
- `record-session` - Log whiteboard interview session
- `update-session-notes` - Participants can update notes
- `award-self-awareness` - Owner rewards for honest interviewers

**Read-Only Functions:**
- `get-session` - Retrieve session details
- `get-interviewer-stats` - Individual interviewer metrics
- `get-company-whiteboard-stats` - Company-level data
- `calculate-cringe-factor` - Compute cringe score
- `get-interviewer-failure-rate` - Percentage of failed interviewers

## Technical Details

**Implementation:**
- Clean Clarity syntax with proper error handling
- No cross-contract calls or trait usage
- Comprehensive data validation
- Efficient map-based storage structures
- Statistical aggregation and calculations

**Data Storage:**
- Challenge/session records with full metadata
- Company-level aggregated statistics
- Reporter/interviewer contribution tracking
- Question difficulty and failure rate analytics

**Error Handling:**
- Input validation (complexity scores, string lengths)
- Authorization checks (owner-only functions)
- Not-found error handling
- Invalid data rejection

## Testing

Both contracts pass `clarinet check` with syntax validation. The project includes TypeScript test scaffolding for comprehensive unit testing.

## Code Quality

- **Total Lines:** 631 lines across both contracts
- **Syntax:** Valid Clarity code
- **Warnings:** Minor unchecked data warnings (expected for public input)
- **Structure:** Clean separation of read-only, public, and private functions

## Why This Matters

This project highlights real issues in technical hiring through functional smart contracts. It provides:

1. **Transparency:** Public record of interview practices
2. **Accountability:** Immutable tracking of interviewer competence
3. **Data:** Statistical analysis of interview/job correlation
4. **Commentary:** Satirical but functional critique of hiring theater

## Next Steps

- Deploy to testnet for community testing
- Integrate with frontend for data visualization
- Add more statistical analysis functions
- Community-driven data collection

---

**Co-Authored-By:** Oz <oz-agent@warp.dev>
