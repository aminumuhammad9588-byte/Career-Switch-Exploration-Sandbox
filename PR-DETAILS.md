## Overview

This PR introduces two smart contracts that help career switchers track their exploration journey on-chain.

## What's Changed

### New Contracts

**bootcamp-syllabus-triangulator.clar** (267 lines)
- Manages bootcamp program registration and tracking
- Records time commitments (hours required)
- Tracks completion percentages and status updates
- Stores curriculum metadata and prerequisites
- Supports multiple users with individual progress tracking

**portfolio-placeholder-generator.clar** (397 lines)
- Creates portfolio project placeholders with full metadata
- Implements customizable design elements (hover effects, colors, animations)
- Tracks project status lifecycle (coming-soon → in-progress → completed)
- Stores technical details (tech stack, repos, demos)
- Includes view counting and visibility controls
- Supports project tagging for categorization

## Key Features

### Bootcamp Triangulator
- ✅ Register bootcamps with name, description, hours, and URL
- ✅ Add metadata (curriculum topics, prerequisites, difficulty)
- ✅ Update completion status and percentage
- ✅ Toggle active/inactive status (creator only)
- ✅ Track total bootcamps per user

### Portfolio Generator
- ✅ Create project placeholders with title and description
- ✅ Customize hover effects and color schemes
- ✅ Add technical stack information
- ✅ Update project status through lifecycle
- ✅ Toggle public/private visibility
- ✅ Track view counts automatically
- ✅ Tag projects for organization

## Data Structures

Both contracts use efficient Clarity data maps:
- User-specific tracking with principal keys
- Nonce-based unique IDs
- Separate metadata storage for optimization
- Public/private functions with proper authorization

## Validation

- ✅ All contracts pass `clarinet check`
- ✅ Input validation on all public functions
- ✅ Authorization checks on creator-only functions
- ✅ Proper error handling with descriptive error codes

## Testing

Contract scaffolding includes:
- TypeScript test files for both contracts
- Unit test infrastructure with Clarinet JS SDK
- Ready for comprehensive test coverage

## Technical Notes

- No cross-contract calls (security isolation)
- No trait usage (simplified design)
- Clean Clarity syntax with proper typing
- Stacks block height for timestamps
- Efficient storage patterns
