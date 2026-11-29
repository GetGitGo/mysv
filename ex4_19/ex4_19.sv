/*
\(\begin{aligned}
D =& \ \bar{A}_3\bar{A}_2A_1A_0 + \bar{A}_3A_2A_1\bar{A}_0 + A_3\bar{A}_2\bar{A}_1A_0 \\
&+ A_3A_2\bar{A}_1\bar{A}_0 + A_3A_2A_1A_0
\end{aligned}\)

\(\begin{aligned}
P =& \ \bar{A}_3A_1A_0 + \bar{A}_3\bar{A}_2A_1 + \bar{A}_2A_1A_0 \\
&+ A_2\bar{A}_1A_0
\end{aligned}\)
*/

// D =A3'A2'A1A0 + A3'A2A1A0' + A3A2'A1'A0 + A3A2A1'A0' + A3A2A1A0
// P = A3'A1A0 + A3'A2'A1 + A2'A1A0 + A2A1'A0

module ex4_19 (
    input  logic A3,
    A2,
    A1,
    A0,
    output logic D,
    P
);

    assign D = ~A3 & ~A2 & A1 & A0 | ~A3 & A2 & A1 & ~A0 | A3 & ~A2 & ~A1 & A0 | A3 & A2 & ~A1 & ~A0 | A3 & A2 & A1 & A0;
    assign P = ~A3 & A1 & A0 | ~A3 & ~A2 & A1 | A2 & ~A1 & A0 | A2 & A1 & ~A0;

endmodule
