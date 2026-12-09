## SLiM 6.0 recipe 16.2: Following a pedigree
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_2_script <- slim_script(

    slim_function("s$ path", "[string$ sep = \",\"]", name = "readMatrix", return_type = "+", body = {
        if (!fileExists(path)) stop("readMatrix(): File not found at path " + path)
        df = readCSV(path, colNames = F, sep = sep)
        m = df.asMatrix()
        return(m)
    }),

    slim_block(initialize(), {
        initializeSLiMModelType("nonWF")
        defineConstant("K", 10)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        m1.convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeMutationRate(1e-07)
        initializeRecombinationRate(1e-08)
        defineConstant("M", readMatrix("mating.txt", sep = ""))
        defineConstant("D", readMatrix("death.txt", sep = ""))
        defineConstant("Mt", drop(M[, 0]))
        defineConstant("Dt", drop(D[, 0]))
    }),

    slim_block(reproduction(), {
        m = M[Mt == community.tick, ]
        for (index in seqLen(nrow(m))) {
            row = m[index, ]
            ind = subpop.subsetIndividuals(tag = row[, 1])
            mate = subpop.subsetIndividuals(tag = row[, 2])
            child = subpop.addCrossed(ind, mate)
            child.tag = row[, 3]
        }
        self.active = 0
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 10)
        p1.individuals.tag = 1:10
    }),

    slim_block(early(), {
        inds = p1.individuals
        inds.fitnessScaling = asFloat(1)
        d = drop(D[Dt == community.tick, 1])
        indices = match(d, inds.tag)
        inds[indices] %.% fitnessScaling = asFloat(0)
    }),

    slim_block(100, late(), {
        sim.simulationFinished()
    })
)

attr(recipe_16_2_script, "original_slim") <- slimr::slim_get_recipe("16.2")
