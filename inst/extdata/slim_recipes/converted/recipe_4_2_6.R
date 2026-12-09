## SLiM 6.0 recipe 4.2.6: Basic output, Custom output with Eidos
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_4_2_6_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 500)
        sim.addSubpop("p2", 500)
    }),

    slim_block(2000, late(), {
        h = sample(sim.subpopulations.haplosomes, 10, T)
        m = sortBy(unique(h.mutations, preserveOrder = F), "position")
        cat("\n\nsegsites: " + size(m) + "\n")
        positions = format("%.6f", m.position/sim.chromosomes.lastPosition)
        cat("positions: " + paste(positions, sep = " ") + "\n")
        for (haplosome in h) {
            hasMuts = (match(m, haplosome.mutations) >= 0)
            cat(paste(asInteger(hasMuts), sep = "") + "\n")
        }
    })
)

attr(recipe_4_2_6_script, "original_slim") <- slimr::slim_get_recipe("4.2.6")
