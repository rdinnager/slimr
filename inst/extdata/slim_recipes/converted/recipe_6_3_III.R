## SLiM 6.0 recipe 6.3: Genomic structure, Part III (Chromosome organization)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_6_3_III_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", asFloat(0))
        initializeMutationType("m3", 0.1, "g", -0.03, 0.2)
        initializeMutationType("m4", 0.8, "e", 0.1)
        initializeGenomicElementType("g1", c(m2, m3, m4), c(2, 8, 0.1))
        initializeGenomicElementType("g2", c(m1, m3), c(9, 1))
        initializeGenomicElementType("g3", c(m1), 1)
        base = 0
        while (base < 100000) {
            nc_length = rdunif(1, 100, 5000)
            initializeGenomicElement(g3, base, base + nc_length - 1)
            base = base + nc_length
            ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1
            initializeGenomicElement(g1, base, base + ex_length - 1)
            base = base + ex_length
            do
            {
                in_length = asInteger(rlnorm(1, log(100), log(1.5))) + 10
                initializeGenomicElement(g2, base, base + in_length - 1)
                base = base + in_length
                ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1
                initializeGenomicElement(g1, base, base + ex_length - 1)
                base = base + ex_length
            }
            while (runif(1) < 0.8) slimr_special__
        }
        nc_length = rdunif(1, 100, 5000)
        initializeGenomicElement(g3, base, base + nc_length - 1)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 5000)
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_6_3_III_script, "original_slim") <- slimr::slim_get_recipe("6.3_III")
