# Educational Grant Writing

Smart contract system that enables comprehensive grant management from opportunity research through proposal submission.

Consultants can add funding opportunities with detailed parameters including funder information, deadlines, and focus areas. Organizations create proposals linked to specific opportunities, build detailed budgets with itemized justifications, and track submissions with confirmation codes. The workflow mimics real-world grant writing processes where proposals evolve from draft status through submission and eventual award decisions.

## Implementation Details

Uses four interconnected data maps: opportunities, proposals, budget items, and submissions. Each proposal connects to an opportunity ID and can have multiple budget items tracked via composite keys. Status management allows proposals to progress through lifecycle stages. Block height timestamps provide temporal ordering for deadlines and submission tracking.

Pretty straightforward implementation that covers most use cases for educational grant consultants who need to coordinate multiple proposals across different funding sources.
