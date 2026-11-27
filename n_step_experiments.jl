using AlgorithmAnalysis

@alg begin
    α, μ, L, v ∈ R, x_0, xs ∈ Rⁿ, f ∈ differentiable_functional(Rⁿ)
    ξ_0, ξ_1, ξ_2, ξ_3, ξ_4, ξ_5 ∈ RandomRⁿ  
end

cdist_x = ((x_0 - xs)^2 <= 1.0)
cf = (f'(xs)^2 == 0.0) ∧ sector_bounded(f, μ, L)

global_constraints = cdist_x ∧ cf

ξ_k = [ξ_0, ξ_1, ξ_2, ξ_3, ξ_4, ξ_5]
max_k = length(ξ_k)

x_k::Vector{Any} = [x_0];

for i in range(1, max_k)
    x_n1 = x_k[end];
    
    push!(x_k, x_n1 - α * (f'(x_n1) + ξ_k[i]))
end

constraint_k::Vector{Any} = [];

for i in eachindex(ξ_k)
    cs = (Var(ξ_k[i]) <= v) ∧ (E(ξ_k[i])^2 == 0.0)

    for j in range(1, i)
        cs = cs ∧ (Cov(ξ_k[i], f'(x_k[j])) == 0.0)

        if j != i
            cs = cs ∧ (Cov(ξ_k[i], ξ_k[j]) == 0.0)
        end
    end

    push!(constraint_k, cs)
end

perf_n::Vector{Any} = map((x) -> E((x - xs)^2), x_k)

iobuf = IOBuffer()

function calculate_measure(α, v, μ, L, n)
    rho = max(1.0 - α*μ, 1.0 - α*L)

    return rho^2^n + α^2 * v^2
end

for (idx, perf) in enumerate(perf_n) 
    for variance in [0.0, 1.0, 2.0, 3.0] 
        for alpha in [0.05, 0.1, 0.15, 0.18]            
            constraints = reduce(∧, constraint_k[1:idx-1]; init = global_constraints)

            with_numerics(parameters = Dict(α => alpha, v => variance, μ => 1.0, L => 10.0)) do
                measure = evaluate(simplify(maximize(perf, constraints)));

                if measure isa Number
                    clamped_measure = measure;
                else
                    clamped_measure = 1000.0
                end
                error = clamped_measure - calculate_measure(alpha, variance, 1.0, 10.0, idx - 1)
                println(iobuf, "Alpha: $(alpha) | Variance: $(variance) | steps: $(idx - 1) | measure: $clamped_measure | error: $error")
            end
        end
        println(iobuf)
    end
    println(iobuf)
end

print(String(take!(iobuf)))

