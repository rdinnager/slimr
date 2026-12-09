## SLiM 6.0 recipe 5.4: The Gravel et al. (2011) model of human evolution II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_5_4_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(2.36e-08)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 9999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", asInteger(round(7310.37086759523)))
    }),

    slim_block(73105, early(), {
        p1.setSubpopulationSize(asInteger(round(14474.5460875357)))
    }),

    slim_block(76968, early(), {
        sim.addSubpopSplit("p2", asInteger(round(1861.28819002769)), p1)
        p1.setMigrationRates(c(p2), c(0.0001524422112))
        p2.setMigrationRates(c(p1), c(0.0001524422112))
    }),

    slim_block(78084, early(), {
        sim.addSubpopSplit("p3", asInteger(round(553.8181989)), p2)
        p2.setSubpopulationSize(asInteger(round(1032.10469573334)))
        p1.setMigrationRates(c(p2, p3), c(2.54332678e-05, 7.770583877e-06))
        p2.setMigrationRates(c(p1, p3), c(2.54332678e-05, 3.115817913e-05))
        p3.setMigrationRates(c(p1, p2), c(7.770583877e-06, 3.115817913e-05))
    }),

    slim_block(78084, 79024, early(), {
        t = sim.cycle - 78084
        p2_size = round(1032.10469573334 * (1 + 0.003784324268)^t)
        p3_size = round(553.8181989 * (1 + 0.004780219543)^t)
        p2.setSubpopulationSize(asInteger(p2_size))
        p3.setSubpopulationSize(asInteger(p3_size))
    }),

    slim_block(79024, late(), {
        p1.outputSample(216)
        p2.outputSample(198)
        p3.outputSample(206)
    })
)

attr(recipe_5_4_II_script, "original_slim") <- slimr::slim_get_recipe("5.4_II")
