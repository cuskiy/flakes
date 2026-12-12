# [System] architecture

## Purpose and constraints

[What belongs to this system? Which external guarantees constrain it? Link
the relevant behavior specs.]

## Components

| Component | Source path | Owns | Depends on | Must not depend on |
| --- | --- | --- | --- | --- |
| [Name] | [Directory] | [Data or responsibility] | [Interface] | [Boundary] |

## Data flow

[Trace a representative request across boundaries. Include storage, errors,
retries and where ownership changes. Label observed and proposed paths.]

## Invariants

[Describe boundaries that must survive refactoring. Link the decisions that
explain them and the tests or contracts that exercise them.]
