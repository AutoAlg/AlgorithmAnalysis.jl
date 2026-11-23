using AlgorithmAnalysis

@alg begin
    X ∈ RandomRⁿ
end

print(X)

@alg begin
    α, μ, L, v ∈ R, x_0, xs ∈ Rⁿ, f ∈ differentiable_functional(Rⁿ)
    ξ ∈ RandomRⁿ  
end

cμ_ξ = (E(ξ)^2 == 0.0)
cdist_x = ((x_0 - xs)^2 <= 1.0)
cf = (f'(xs)^2 == 0.0) ∧ sector_bounded(f, μ, L)
cξ_1 = (Var(ξ) <= v)

constraints = cμ_ξ ∧ cdist_x ∧ cf ∧ cξ_1


x_1 = x_0 - α * (f'(x_0) + ξ)
x_2 = x_1 - α * (f'(x_1) + ξ)
x_3 = x_2 - α * (f'(x_2) + ξ)

perf_1 = E((x_1 - xs)^2)
perf_2 = E((x_2 - xs)^2)
perf_3 = E((x_3 - xs)^2)


iobuf = IOBuffer()
for alpha in range(0.01, 0.5, 25) # [0.1, 0.3, 0.4, 0.5] # 0.2 errors
    for variance in range(0.01, 1.25, 25) # 0.5[0.0, 1.0, 2.0, 3.0]
        for (perf_n, perf) in [(1, perf_1), (2, perf_2), (3, perf_3)]
            with_numerics(parameters = Dict(α => alpha, v => 1.0, μ => 1.0, L => 10.0)) do
                measure = evaluate(simplify(maximize(perf_1, constraints)));

                if measure isa Number
                    clamped_measure = measure;
                else
                    clamped_measure = "DNF"
                end
                println(iobuf, "Alpha: $(alpha) | Variance: $(variance) | perf: $(perf_n) measure: $clamped_measure")
            end
        end
    end
end

print(String(take!(iobuf)))