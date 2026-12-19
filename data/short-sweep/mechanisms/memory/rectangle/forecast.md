# External rectangle test fixed before trajectory extraction

Input is the LLRRRL increasing rectangle in Victor Lutfalla’s [Sideways on the highways, Theorem 1](https://arxiv.org/pdf/2505.05426), using the [author's rectangle demonstration](https://lutfalla.fr/ant/highway.html?antword=LLRRRL&t=rectangle). Use his grid indexing and head direction. Change screen y to north-positive y once. First check the reported 600+128n revolution clock and (2,2) displacement. If the demonstration uses a different phase, record the difference explicitly.

The four circuits and the two-unit displacement suggest shifts between adjacent corners of the square with coordinates ±2, with one repeated side link in each increasing section. The elapsed time should be asymptotic to 64 n². With 16 n² interior area, the expected discovery rate is 1/4 if coverage is dense. The maximum nonzero-read lag should have order √t.

The stronger test is whether this gives the same interior law as the 18-letter rate-1/4 control. Predict a bounded or zero part of mass 5/8 and an atom of mass 3/8 at normalised age 8. In units of the revolution index this would put 48 of 128 coefficients at 64. The count and constant are extrapolations from the other rule, not consequences of the area rate.
