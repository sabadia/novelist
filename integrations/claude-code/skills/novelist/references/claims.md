# Claims, the delta and findings

What you read out of a scene, and how the server treats it. The extractor's task in `novelist_check_scene`
repeats the entity table and the canon the scene may rely on; this is the vocabulary.

## Claims: new facts the scene establishes

```json
{"subject": "<entity id>", "predicate": "located_at", "object_entity": "<entity id>",
 "quote": "words copied exactly from your prose", "known_to": null}
```

- Exactly one of `object_entity` (another entity) and `object_value` (a string) is set.
- `quote` is found in your text by the server. Typographic quotes, dashes, joiners and runs of spaces are
  tolerated; a different wording is not. A claim whose quote is missing, or that names an unknown entity, is
  dropped and counted in `claims_dropped`.
- `known_to` lists the entity ids that know the fact; leave it null if everyone does. A secret lists only
  those who know it.

## Predicates the checks use

| Predicate | `object_entity` / `object_value` | The check |
|---|---|---|
| `located_at` | a place id | where a character is; a move is not an error (it is advisory) |
| `status` | `alive`, `dead`, `missing` | a dead character may not be on stage |
| `injury` | `right_hand:lost` (part:condition) | a lost, broken or bound part may not be used |
| `possesses` | an item id or text | |
| `knows` | a fact | who knows what |

Other `snake_case` predicates are kept as facts when they matter later. For an explicit novel the extractor
task also names `relationship_stage`, `clothing` and `knows_affair`.

## The delta: what happens in the scene

```json
{"ordinal": 12, "location": "<place id>",
 "appearances": [{"character": "<id>", "present": true, "arrives": false}],
 "uses": [{"character": "<id>", "uses": "right_hand"}],
 "disclosures": [{"character": "<id>", "assertion_id": "<canon id>", "learned_here": false}]}
```

- `present` is true for a character on stage; a character only remembered or mentioned is `present: false`.
- `arrives` is true when the scene brings the character to a new place, so their old location is fine.
- A `disclosure` is a character stating or acting on a canon fact. Asking, guessing or suspecting is not
  one. Set `learned_here` when the scene is how they find out. `assertion_id` must be an id from the canon list.
- `ordinal` is filled in by the server.

## Findings: your review

`findings` answers the review tasks: contradictions with canon, each with `evidence` (the exact words),
`reason` and `repair`. Return an empty list if there are none. A finding that agrees with canon sets
`contradicts` to false. Answer the `suspicion_review` in `suspicion_findings`: an empty list dismisses the
suspicions, a finding confirms one.

## What blocks a commit

`blocking` violations and contradicting findings count as unresolved. A commit is refused if there are more
than `accept_unresolved`, or if the draft guard or the floor says so. Violation codes are
`continuity.character_dead`, `character_absent`, `injury_contradicted`, `knowledge_leak`,
`timeline_order`, `unknown_assertion`, `canon_conflict`; `location_mismatch` is advisory only.
