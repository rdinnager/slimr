## SLiM 6.0 recipe 16.6: Sperm storage with a survival() callback
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_6_script <- slim_script(

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        initializeSLiMOptions(keepPedigrees = T)
        initializeSex()
        defineConstant("K", 500)
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(reproduction(p1), {
        matureFemales = subpop.subsetIndividuals(sex = "F", minAge = 7)
        for (female in matureFemales) {
            if (female.tag < 0) {
                mate = subpop.sampleIndividuals(1, sex = "M", minAge = 7)
            } else {
                mate = sim.individualsWithPedigreeIDs(female.tag)
            }
            if (mate.size()) {
                female.tag = mate.pedigreeID
                subpop.addCrossed(female, mate, count = rpois(1, 5))
            } else {
                catn(sim.cycle + ": No mate found for tag " + female.tag)
            }
        }
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 100)
        p1inds = p1.individuals
        p1inds.age = rdunif(size(p1.individuals), min = 0, max = 10)
        p1inds.tag = -1
        sim.addSubpop("p1000", 0)
    }),

    slim_block(early(), {
        offspringFemales = p1.subsetIndividuals(sex = "F", maxAge = 0)
        offspringFemales.tag = -1
        p1.fitnessScaling = K/p1.individualCount
        p1000.individuals.tag = 0
        maleRefs = p1.subsetIndividuals(sex = "F") %.% tag
        maleRefs = maleRefs[maleRefs != -1]
        referencedDeadMales = sim.individualsWithPedigreeIDs(maleRefs, p1000)
        referencedDeadMales.tag = 1
    }),

    slim_block(survival(p1), {
        if (!surviving) if (individual.sex == "M") return(p1000)
        return(NULL)
    }),

    slim_block(survival(p1000), {
        return((individual.tag == 1))
    }),

    slim_block(late(), {
        catn(sim.cycle + ": p1 (" + p1.individualCount + ")" + ", p1000 (" + p1000.individualCount + ")")
    }),

    slim_block(10000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_16_6_script, "original_slim") <- slimr::slim_get_recipe("16.6")
