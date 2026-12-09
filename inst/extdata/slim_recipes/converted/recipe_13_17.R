## SLiM 6.0 recipe 13.17: Using a mutation() callback to customize mutation generation in a triallelic model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_17_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("L", 200)
        defineConstant("A", 0.01)
        initializeTrait("trait", "a", individualOffsetSD = asFloat(1), substitutionAccumulation = F)
        initializeMutationType("m1", NAN, "f", -A)
        initializeMutationType("m2", NAN, "f", +A)
        c(m1, m2) %.% convertToSubstitution = F
        c(m1, m2) %.% mutationStackGroup = 1
        c(m1, m2) %.% mutationStackPolicy = "l"
        c(m1, m2) %.% color = c("red", "cornflowerblue")
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeMutationRate(1e-05)
        initializeRecombinationRate(0.5)
    }),

    slim_block(mutation(m1), {
        if (size(originalMuts)) return(NULL)
        return((rdunif(1) == 0) %?% MMINUS[mut.position] %else% MPLUS[mut.position])
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 5000)
        chr = sim.chromosome
        defineConstant("MMINUS", chr.createMutation(m1, seqLen(L)))
        defineConstant("MPLUS", chr.createMutation(m2, seqLen(L)))
        for (h in p1.individuals.haplosomes) {
            plus_minus = ifelse(rdunif(L) == 0, MMINUS, MPLUS)
            half_empty = plus_minus[rdunif(L) == 1]
            h.addMutations(half_empty)
        }
    }),

    slim_block(1, 1000, late(), {
        sim.demandPhenotype(NULL, "trait")
        inds = p1.individuals
        inds.fitnessScaling = dnorm(inds.trait, asFloat(2), asFloat(1))
        catn(community.tick + " : " + mean(inds.trait))
    })
)

attr(recipe_13_17_script, "original_slim") <- slimr::slim_get_recipe("13.17")
