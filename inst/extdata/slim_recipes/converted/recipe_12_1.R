## SLiM 6.0 recipe 12.1: Social learning of cultural traits
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_12_1_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeMutationType("m2", 0.5, "f", 0.1)
        m2.convertToSubstitution = F
        initializeGenomicElementType("g1", c(m1, m2), c(0.99, 0.01))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 1000)
        p1.individuals.tagL0 = (runif(1000) < 0.5)
    }),

    slim_block(modifyChild(), {
        parentCulture = mean(c(parent1.tagL0, parent2.tagL0))
        childCulture = (runif(1) < 0.1 + 0.8 * parentCulture)
        child.tagL0 = childCulture
        return(T)
    }),

    slim_block(mutationEffect(m2), {
        if (individual.tagL0) return(effect) else return(asFloat(1))
    }),

    slim_block(10000, early(), {
        sim.simulationFinished()
    })
)

attr(recipe_12_1_script, "original_slim") <- slimr::slim_get_recipe("12.1")
