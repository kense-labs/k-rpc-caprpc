---- MODULE Contract ----
\* sync: 151d2fa11ddae93e5d0840c550e3267cef4e666f
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@151d2fa
\* anchor accepted: verification/model.k:5@151d2fa
\* anchor post: verification/model.k:5@151d2fa
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {16,17,19,20,22,23}
Observed == {16,17,19,20,22,23}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@151d2fa
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
