## SLiM 6.0 recipe 16.10: Modeling pseudo-autosomal regions (PARs) with addMultiRecombinant()
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_16_10_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("A1_LEN", 20000000)
        defineConstant("PAR1_LEN", 2771479)
        defineConstant("PAR2_LEN", 329513)
        defineConstant("X_LEN", 156040895 - (PAR1_LEN + PAR2_LEN))
        defineConstant("Y_LEN", 57227415 - (PAR1_LEN + PAR2_LEN))
        defineConstant("MU", 1e-08)
        defineConstant("R", 1e-07)
        defineConstant("N", 500)
        defineConstant("REC", N * 10)
        defineConstant("RUNTIME", N * 50)
        initializeSLiMModelType("nonWF")
        initializeSex()
        initializeMutationType("m1", 0.5, "f", asFloat(0)) %.% convertToSubstitution = T
        initializeGenomicElementType("g1", m1, asFloat(1))
        for (id in slimr_zip(1:5, length = c(A1_LEN, PAR1_LEN, X_LEN, Y_LEN, PAR2_LEN), type = c("A", "A", "X", "Y", "A"), symbol = c("A1", "P1", "X", "Y", "P2"))) {
            chr = initializeChromosome(id, length, type = type, symbol = symbol)
            initializeGenomicElement(g1)
            initializeMutationRate(MU)
            initializeRecombinationRate(R)
            defineConstant(paste0("CHR_", symbol), chr)
        }
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", N)
    }),

    slim_block(REC, late(), {
        log = community.createLogFile("PAR_Ne.csv", logInterval = 10)
        log.addTick()
        log.addCustomColumn("Ne_A1", "estimateNe_Heterozygosity(p1, CHR_A1);")
        log.addCustomColumn("Ne_P1", "estimateNe_Heterozygosity(p1, CHR_P1);")
        log.addCustomColumn("Ne_X", "estimateNe_Heterozygosity(p1, CHR_X);")
        log.addCustomColumn("Ne_Y", "estimateNe_Heterozygosity(p1, CHR_Y);")
        log.addCustomColumn("Ne_P2", "estimateNe_Heterozygosity(p1, CHR_P2);")
        defineConstant("LOG", log)
    }),

    slim_block(reproduction(), {
        for (i in seqLen(N)) {
            parentF = p1.sampleIndividuals(1, sex = "F")
            parentM = p1.sampleIndividuals(1, sex = "M")
            breaks_F_P1 = CHR_P1.drawBreakpoints(parent = parentF)
            breaks_F_X = CHR_X.drawBreakpoints(parent = parentF)
            breaks_F_P2 = CHR_P2.drawBreakpoints(parent = parentF)
            breaks_M_P1 = CHR_P1.drawBreakpoints(parent = parentM)
            breaks_M_P2 = CHR_P2.drawBreakpoints(parent = parentM)
            strands_F_P1 = parentF.haplosomesForChromosomes(CHR_P1)
            strands_F_X = parentF.haplosomesForChromosomes(CHR_X)
            strands_F_P2 = parentF.haplosomesForChromosomes(CHR_P2)
            strands_M_P1 = parentM.haplosomesForChromosomes(CHR_P1)
            strands_M_X = parentM.haplosomesForChromosomes(CHR_X)[0]
            strands_M_Y = parentM.haplosomesForChromosomes(CHR_Y)
            strands_M_P2 = parentM.haplosomesForChromosomes(CHR_P2)
            initial_F_P1 = rbinom(1, 1, 0.5)
            initial_M_P1 = rbinom(1, 1, 0.5)
            s1_F_P1 = strands_F_P1[initial_F_P1]
            s2_F_P1 = strands_F_P1[1 - initial_F_P1]
            s1_M_P1 = strands_M_P1[initial_M_P1]
            s2_M_P1 = strands_M_P1[1 - initial_M_P1]
            pattern = sim.addPatternForRecombinant(CHR_P1, NULL, s1_F_P1, s2_F_P1, breaks_F_P1, s1_M_P1, s2_M_P1, breaks_M_P1, randomizeStrands = F)
            initial_F_X = initial_F_P1
            if (size(breaks_F_P1)%%2 == 1) initial_F_X = 1 - initial_F_X
            if (runif(1) < R) initial_F_X = 1 - initial_F_X
            initial_M_XY = initial_M_P1
            if (size(breaks_M_P1)%%2 == 1) initial_M_XY = 1 - initial_M_XY
            if (runif(1) < R) initial_M_XY = 1 - initial_M_XY
            sex = ((initial_M_XY == 0) %?% "F" %else% "M")
            s1_F_X = strands_F_X[initial_F_X]
            s2_F_X = strands_F_X[1 - initial_F_X]
            if (sex == "F") {
                sim.addPatternForRecombinant(CHR_X, pattern, s1_F_X, s2_F_X, breaks_F_X, strands_M_X, NULL, NULL, sex = sex, randomizeStrands = F)
                sim.addPatternForNull(CHR_Y, pattern, sex = sex)
            } else {
                sim.addPatternForRecombinant(CHR_X, pattern, s1_F_X, s2_F_X, breaks_F_X, NULL, NULL, NULL, sex = sex, randomizeStrands = F)
                sim.addPatternForClone(CHR_Y, pattern, parent = parentM, sex = sex)
            }
            initial_F_P2 = initial_F_X
            if (size(breaks_F_X)%%2 == 1) initial_F_P2 = 1 - initial_F_P2
            if (runif(1) < R) initial_F_P2 = 1 - initial_F_P2
            initial_M_P2 = initial_M_XY
            if (runif(1) < R) initial_M_P2 = 1 - initial_M_P2
            s1_F_P2 = strands_F_P2[initial_F_P2]
            s2_F_P2 = strands_F_P2[1 - initial_F_P2]
            s1_M_P2 = strands_M_P2[initial_M_P2]
            s2_M_P2 = strands_M_P2[1 - initial_M_P2]
            sim.addPatternForRecombinant(CHR_P2, pattern, s1_F_P2, s2_F_P2, breaks_F_P2, s1_M_P2, s2_M_P2, breaks_M_P2, randomizeStrands = F)
            subpop.addMultiRecombinant(pattern, sex = sex, parent1 = parentF, parent2 = parentM, randomizeStrands = F)
        }
        self.active = 0
    }),

    slim_block(2, Inf, early(), {
        adults = p1.subsetIndividuals(minAge = 1)
        sim.killIndividuals(adults)
    }),

    slim_block(REC, (RUNTIME + 1), early(), {
        if ((community.tick%%10 == 1) & exists("slimgui")) {
            ticks = slimgui.logFileData(LOG, "tick")
            Ne_A1 = slimgui.logFileData(LOG, "Ne_A1")
            Ne_P1 = slimgui.logFileData(LOG, "Ne_P1")
            Ne_X = slimgui.logFileData(LOG, "Ne_X")
            Ne_Y = slimgui.logFileData(LOG, "Ne_Y")
            Ne_P2 = slimgui.logFileData(LOG, "Ne_P2")
            plot = slimgui.createPlot("Ne Estimates", xrange = c(REC, RUNTIME), yrange = c(0, N * 2), xlab = "Tick", ylab = "Population size", width = 1000, height = 400)
            plot.axis(2, at = c(0, N, N * 2))
            plot.abline(h = N, color = "black", lwd = asFloat(2))
            plot.lines(ticks, Ne_A1, "chartreuse3", lwd = asFloat(2))
            plot.abline(h = mean(Ne_A1), color = "chartreuse3", lwd = asFloat(1))
            plot.lines(ticks, Ne_P1, "turquoise3", lwd = asFloat(2))
            plot.abline(h = mean(Ne_P1), color = "turquoise3", lwd = asFloat(1))
            plot.lines(ticks, Ne_X, "red", lwd = asFloat(2))
            plot.abline(h = mean(Ne_X), color = "red", lwd = asFloat(1))
            plot.lines(ticks, Ne_Y, "orchid2", lwd = asFloat(2))
            plot.abline(h = mean(Ne_Y), color = "orchid2", lwd = asFloat(1))
            plot.lines(ticks, Ne_P2, "cornflowerblue", lwd = asFloat(2))
            plot.abline(h = mean(Ne_P2), color = "cornflowerblue", lwd = asFloat(1))
            plot.addLegend("topLeft", labelSize = 12)
            plot.legendLineEntry("N", "black", lwd = asFloat(2))
            plot.legendLineEntry("Ne (A1)", "chartreuse3", lwd = asFloat(2))
            plot.legendLineEntry("Ne (P1)", "turquoise3", lwd = asFloat(2))
            plot.legendLineEntry("Ne (X)", "red", lwd = asFloat(2))
            plot.legendLineEntry("Ne (Y)", "orchid2", lwd = asFloat(2))
            plot.legendLineEntry("Ne (P2)", "cornflowerblue", lwd = asFloat(2))
            if (community.tick == RUNTIME + 1) {
                plot.write("Ne_EST.pdf")
                sim.simulationFinished()
            }
        }
    }),

    slim_function("o<Subpopulation>$ subpop", "[No<Chromosome>$ chromosome = NULL]", name = "estimateNe_Heterozygosity", return_type = "float", body = {
        if (isNULL(chromosome)) {
            if (size(sim.chromosomes) == 1) chromosome = sim.chromosomes else stop("ERROR: in a multi-chrom model, a chromosome must be supplied.")
        }
        haplosomes = subpop.haplosomesForChromosomes(chromosome, includeNulls = F)
        pi = calcHeterozygosity(haplosomes)
        return(pi/(4 * MU))
    })
)

attr(recipe_16_10_script, "original_slim") <- slimr::slim_get_recipe("16.10")
