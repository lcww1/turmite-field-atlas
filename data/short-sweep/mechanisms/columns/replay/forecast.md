# Forecast of local incoming contacts

This is an exploratory prediction of an archived trajectory property. The original durations and the fact that there is a long second upper spell at resets were already known. I inspected the early 140–499 walk, archived raw samples, and the short marker calculation before writing it. The new instrument will collect all eight-cell observations on columns 500 through 8,191 inclusive. Report columns with a pre-existing capture separately.

Put b = 90 + 3·2^k for integer k ≥ 4. In the footprint [x−7,x−4] × [−3,−2], record the first entrance after the lead and every subsequent entrance until the second downward exit at row −4. Coordinates relative to x are denoted here by positive distances west.

* Even x. Before the descending contact at 6 there should be zero west contacts on x = b − 2, b, b + 2, b + 4, b + 6, b + 8 and three west contacts elsewhere. A west contact means entering eastward from outside, at 7 on row −2. The lower excursion returns at 5. At reset b itself the subsequent descending contacts are 6,6,6. At every other even crossing there is a single descending contact at 4.
* Odd x. At b+1 the descending contact is 5, otherwise the descending contacts are 7,7. The lower excursion returns at 6.
* The four entry boards are those in Ports.lean with the After states at b+1 and b+2. The predicted states give the cited local exits and required colours even when some of the cells are not visited.

Score all columns. A single disagreement falsifies this forecast at that point. Do not alter the forecast to accommodate it. This threshold was selected after other results were known. No prospective claim concerns the overall timing or duration formulas.
