# Planner contract test cases (manual until JUnit wiring)
- Empty request: UI must not create a plan.
- Ordinary request: returns three steps.
- Request mentioning pay/purchase/publish/send/delete/transfer: includes explicit human confirmation step.
- Planner is deterministic and must never be labelled as a generative AI model.
