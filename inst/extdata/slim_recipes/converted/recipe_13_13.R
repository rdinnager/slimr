## SLiM 6.0 recipe 13.13: A sexually dimorphic quantitative trait (differential expression)
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_13_script <- slim_script(

    slim_block(initialize(), {
        initializeSex()
        initializeTrait("plumage", "additive")
        initializeMutationType("m1", NAN, "f", asFloat(0))
        initializeMutationType("m2", NAN, "n", asFloat(0), 0.1) %.% color = "red"
        initializeGenomicElementType("g1", c(m1, m2), c(asFloat(1), 0.1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 500)
        defineConstant("LOG", community.createLogFile("log.txt"))
        LOG.addTick()
        LOG.addSuppliedColumn("plumage")
    }),

    slim_block(1, 20000, late(), {
        males = p1.subsetIndividuals(sex = "M")
        males.demandPhenotypeForIndividuals("plumage")
        plumage = pmax(asFloat(0), males.plumage)
        plumageBenefit = asFloat(5) * sqrt(plumage)
        plumageCost = -1.5 * plumage
        males.fitnessScaling = pmax(1e-05, plumageBenefit + plumageCost)
        LOG.setSuppliedValue("plumage", mean(plumage))
        LOG.logRow()
    })
)

attr(recipe_13_13_script, "original_slim") <- slimr::slim_get_recipe("13.13")
