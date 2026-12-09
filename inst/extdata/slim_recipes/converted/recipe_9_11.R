## SLiM 6.0 recipe 9.11: Effective population size versus census population size
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_9_11_script <- slim_script(

    slim_block(initialize(), {
        defineGlobal("N", 1000)
        defineGlobal("L", 10000000)
        defineGlobal("MU", 1e-07)
        defineGlobal("R", 1e-08)
        defineGlobal("S", asFloat(2))
        initializeSLiMOptions(keepPedigrees = T)
        initializeMutationRate(MU)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", S)
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, L - 1)
        initializeRecombinationRate(R)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", N)
        p1.setValue("previous_N", p1.individualCount)
        defineConstant("LOG", community.createLogFile("Ne_log.csv"))
        LOG.addCycle()
        LOG.addCustomColumn("N(t-1)", "p1.getValue('previous_N');")
        LOG.addCustomColumn("N(t)", "p1.individualCount;")
        LOG.addCustomColumn("freq", "mutTypeFrequency(m2);")
        LOG.addCustomColumn("Ne_heterozygosity", "estimateNe_Heterozygosity(p1);")
        LOG.addCustomColumn("Ne_inbreeding", "estimateNe_Inbreeding(p1);")
    }),

    slim_block(2, Inf, late(), {
        LOG.logRow()
        p1.setValue("previous_N", p1.individualCount)
    }),

    slim_block(10000, late(), {
        target = sample(p1.haplosomes, 1)
        target.addNewDrawnMutation(m2, integerDiv(L, 2))
    }),

    slim_block(20000, late(), {
        sim.simulationFinished()
    }),

    slim_function("o<MutationType>$ mutType", name = "mutTypeFrequency", return_type = "float", body = {
        muts = sim.mutationsOfType(mutType)
        if (muts.size() > 0) return(sim.mutationFrequencies(NULL, muts))
        return(NULL)
    }),

    slim_function("o<Subpopulation>$ subpop", "[No<Chromosome>$ chromosome = NULL]", name = "estimateNe_Heterozygosity", return_type = "float", body = {
        if (isNULL(chromosome)) {
            if (size(sim.chromosomes) == 1) chromosome = sim.chromosomes else stop("ERROR: in a multi-chrom model, a chromosome must be supplied.")
        }
        haplosomes = subpop.haplosomesForChromosomes(chromosome, includeNulls = F)
        pi = calcHeterozygosity(haplosomes)
        return(pi/(4 * MU))
    }),

    slim_function("o<Subpopulation>$ subpop", "i$ previous_N", name = "tabulateFecundity", return_type = "integer", body = {
        parentIDs = subpop.individuals.pedigreeParentIDs
        rescaledParentIDs = parentIDs - min(parentIDs)
        return(tabulate(rescaledParentIDs, previous_N - 1))
    }),

    slim_function("o<Subpopulation>$ subpop", name = "estimateNe_Inbreeding", return_type = "float", body = {
        previous_N = subpop.getValue("previous_N")
        k = tabulateFecundity(subpop, previous_N)
        return((previous_N * mean(k) - 2)/(mean(k) - 1 + var(k)/mean(k)))
    })
)

attr(recipe_9_11_script, "original_slim") <- slimr::slim_get_recipe("9.11")
