# 001 · Isolate proofs from review artifacts

Accepted locally for M3. The default output tree also contains local proofs
and scratch files. A recursive upload would include unrelated and potentially
restricted material. Stage a fresh, flat-purpose directory from the verified
public manifest. Preserve the selected source images and original licenses.
Fail on linked paths and mismatched hashes. Serialize writers per destination,
restore managed files on replacement failure and report alternate output on
contention. Separate output paths are still required for parallel work.
