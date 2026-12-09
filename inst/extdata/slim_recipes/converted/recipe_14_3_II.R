## SLiM 6.0 recipe 14.3: Reading initial simulation state from an MS output file II
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_3_II_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", 1000)
        lines = readFile("ms.txt")
        index = 0
        while (lines[index] != "//") index = index + 1
        index = index + 1
        if (index + 2 + p1.individualCount * 2 > size(lines)) stop("File is too short; terminating.")
        segsitesLine = lines[index]
        index = index + 1
        parts = strsplit(segsitesLine)
        if (size(parts) != 2) stop("Malformed segsites.")
        if (parts[0] != "segsites:") stop("Missing segsites.")
        segsites = asInteger(parts[1])
        positionsLine = lines[index]
        index = index + 1
        parts = strsplit(positionsLine)
        if (size(parts) != segsites + 1) stop("Malformed positions.")
        if (parts[0] != "positions:") stop("Missing positions.")
        positions = asFloat(parts[1:(size(parts) - 1)])
        L = sim.chromosome.lastPosition
        intPositions = asInteger(round(positions * L))
        muts = sim.chromosome.createMutation(m1, intPositions)
        for (g in p1.haplosomes) {
            f = asLogical(asInteger(strsplit(lines[index], "")))
            index = index + 1
            g.addMutations(muts[f])
        }
        community.tick = 20000
        sim.cycle = 20000
    }),

    slim_block(30000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_14_3_II_script, "original_slim") <- slimr::slim_get_recipe("14.3_II")
