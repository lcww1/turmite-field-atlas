# A repeatable band with an open side

Consider the region

    0 ≤ j = 1−(x−y) < 9+4k,     k ≥ 0.

The lower side has largest j. A controller starts each excursion by supplying an eastbound head just inside that side. Run the genuine LRL steps, including all writes, until the head leaves through the lower side. The controller chooses the next entry, retaining the entire tape. No motion from one exit to the next entry is asserted. The top side stays closed.

For every k this model admits an infinite schedule with finite initial paint and 12 excursions per translation by (2,2). Each interior cut carries at most 12 crossings each way per schedule period. One excursion penetrates from the lower side to the top. The construction rules out a proof that forces ever more crossings solely from increasing the number of levels in this one-sided model.

## Exact data

[band.txt](band.txt) gives a base of nine rows and four more rows to append repeatedly. Each line has two semicolon-terminated words for residues y = 0,1 modulo two. A digit 2a+b denotes an arrival from above when a = 1 and a departure upwards when b = 1. The word is the complete list at one site in the two-sided repetition of the schedule. Copies are shifted by (2,2).

[band.py](band.py) checks the letters, joins visits in ordinal order along each directed edge and decomposes the resulting graph into chains from the open side back to that side. Every visit is used exactly once. The checker orders the chains by starting residue, then by index within that site's list. These chains, repeated with integer copy labels, are the excursions.

For a chain i, its copy z is scheduled at the ordering key

    SLOT[i] + 144z.

These are order labels, not physical move counts. They are distinct because the 12 SLOT constants have distinct residues modulo 144. Each chain runs to completion before the next. At a representative visit occurring s copies along a chain from its start, the chain that supplies this visit has label SLOT[i]−144s. The checker enforces the chronological order on every site's successive visits. For visits in the same chain, different copies are ordered by label and visits in one copy follow their actual step indices. For different chains i,h with offsets s,t, the required comparison is

    SLOT[h] − SLOT[i] > 144(t−s).

It suffices to retain the largest right-hand coefficient t−s per ordered pair. Every visited site consequently sees exactly its prescribed cyclic sequence starting at zero.

## Why the four rows can repeat

The boundary data consist of each chain's starting and ending residue and local ordinal, the copy shift between them, and the maximum comparison coefficient for each ordered pair of distinct chains. The nine-row and thirteen-row bands have **identical boundary data**, with 12 chains and 20 comparison coefficients. The new cut counts are 12,12,12,12.

To see sufficiency, regard an old chain as a single ordered interval when appending the four rows. Its endpoints and shift determine all attachments to the extension by ordinal matching. The parity of the next row is unchanged. Replacing each old chain by a chain with the same endpoint data therefore gives exactly the same concatenations of intervals and new visits. Old comparisons within one old chain stay valid because the occurrence order is preserved, including the order of distinct copies.

For comparisons between different old chains, each old interval i now occurs in some new chain U at a fixed copy displacement cᵢ. A former comparison coefficient t−s between i,h becomes

    (t−s) + cₕ − cᵢ.

For fixed i,h the correction is common to every such comparison. The largest old coefficient therefore suffices. If the two intervals end up in the same new chain, a zero corrected coefficient requires their concatenation order to agree. This too depends only on the order of the whole intervals. Negative coefficients impose no extra order there, and positive ones are forbidden. The new rows supply the same comparisons as in the checked extension. This proves by substitution that the same boundary data and valid order persist after every append. Traversal times can increase without changing the summary. The top row remains occupied because all old visits are retained inside the new chains.

## Starting with finite paint

Cut the two-sided schedule immediately before key zero. On any site used in the future put the number of earlier visits modulo three. All other sites can be blank. For a fixed level and residue, every visit's label on copy z is a fixed integer plus 144z. Only finitely many copies have visits on both sides of zero. There are finitely many levels and residues for fixed k, so this is finite paint. Induction on the ordered future excursions gives the stated realization.

As a separate check the code constructs this paint and physically replays four translated batches on 9, 13, 17 and 41 levels. It compares every position to the certificate and checks the exit heading. See [band-check.txt](band-check.txt). Neither the external transfers between excursions nor the prepared paint are justified by an ordinary blank walk. Indeed [the opposite-edge enumeration](CHRONOLOGY.md) excludes any complete LRL translation by (2,2) with this crossing cap on every cut.

## A nonzero read within one uninterrupted excursion

The crossing bound does **not** bound memory radius. Number chains, visits and move offsets from zero. In chain 7, with k ≥ 1, one cell is visited consecutively at offsets

    42    and    70 + 64(k−1).

The second read has colour 1 and age 28 + 64(k−1). Between these visits the head reaches the top at displacement (5, 1−4k) from that cell. Thus the maximum-norm radius of this read interval is at least max(5,4k−1). Both visits and the entire intervening excursion follow the ordinary walk with no controller action. One can start at the entry to this particular excursion with the then-current finite paint. Varying k varies that paint.

Here are the details of the induction, with copy numbers relative to the start of chain 7. The checked extension places each old chain into exactly one new chain. All old chains except 7 and 8 retain their lengths when the boundary is replaced because they touch none of the old rows in the enlarged construction. Each of the two exceptional chains contains its own previous version exactly once and excludes the other. The change in length is therefore constant, read from the first extension. Chain 7 has length L(k) = 43 + 64k. Its old copy starts at offset 24 with copy shift −2. The top visit initially has offset 28 and shift −3, so it has offset 28 + 24k and shift −3−2k.

In the last row at even y, local visit 3 belongs to chain 7 at shift −1 and offset 18. Local visit 4 starts chain 1 with shift zero. These positions persist because their initial portions on the new rows precede the embedded long chains. More explicitly, the first 24 moves of the new chain 7 consist of new visits and copies of the fixed-length chains 4 and 6. The new chain 1 has no old portion.

After an extension, these two consecutive visits are now four rows above the last row. The first occurs at offset 24 + 18 and shift −2−1. The second has shift −3 and occurs at offset 24 + L(k−1) + 3, since the inserted chain 1 starts three moves after the embedded chain 7 ends. The matching shifts put the visits at the same physical site. Visit 4 reads 4 modulo 3, which is 1. The site has coordinates (−9−4k,−6) in copy zero. The top site has coordinates (−4−4k,−5−4k). These give the displacement above. The script checks the substitution for every old visit and directly checks the age and displacement during the longer replays.

Even the last visit of chain 7 is a nonzero read. It is local visit 7 on that bottom residue, following visit 6 in chain 3. This interval crosses an exterior choice, which is why the uninterrupted pair above is the stronger witness.
