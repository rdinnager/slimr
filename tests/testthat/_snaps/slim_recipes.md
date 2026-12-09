# Retrieving SLiM recipes works

    Code
      cat(recipe_2)
    Output
      // Keywords: parameter, constant, symbol, global, define
      
      initialize()
      {
      	// define some global constants for parameters
      	defineConstant("MU", 1e-7);
      	defineConstant("L", 1e5);
      	defineConstant("R", 1e-8);
      	defineConstant("N", 500);
      	
      	initializeMutationRate(MU);
      	initializeMutationType("m1", 0.5, "f", 0.0);
      	initializeGenomicElementType("g1", m1, 1.0);
      	initializeGenomicElement(g1, 0, L - 1);
      	initializeRecombinationRate(R);
      }
      1 early() {
      	sim.addSubpop("p1", N);
      }
      20*N early() {
      	sim.simulationFinished();
      }

# All SLiM recipes can be converted to slimr_script objects properly

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("MU", 1e-07);
          defineConstant("L", 100000);
          defineConstant("R", 1e-08);
          defineConstant("N", 500);
          initializeMutationRate(MU);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(R);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", N);
      }
      
      block_3:20 * N early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 late() {
          sim.outputFull();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 late() {
          p1.outputSample(10);
      }
      
      block_4:10000 late() {
          sim.outputFull();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.01);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
          p1.setMigrationRates(p2, 0.01);
          p2.setMigrationRates(p1, 0.01);
      }
      
      block_3:10000 late() {
          allIndividuals = sim.subpopulations.individuals;
          w = asFloat(allIndividuals.countOfMutationsOfType(m2) + 1);
          sampledIndividuals = sample(allIndividuals, 10, weights = w);
          sampledIndividuals.haplosomes.outputHaplosomes();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 late() {
          p1.outputSample(10);
      }
      
      block_4:10000 late() {
          sim.outputFull();
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 999999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          sim.addSubpop("p2", 1000);
          p1.setMigrationRates(p2, 0.001);
          p2.setMigrationRates(p1, 0.001);
          log = community.createLogFile("sim_log.txt", logInterval = 10);
          log.addCycle();
          log.addCustomColumn("FST", "calcFST(p1.haplosomes, p2.haplosomes);");
      }
      
      block_3:20000 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
      }
      
      block_3:2000 late() {
          h = sample(sim.subpopulations.haplosomes, 10, T);
          m = sortBy(unique(h.mutations, preserveOrder = F), "position");
          cat("\n\nsegsites: " + size(m) + "\n");
          positions = format("%.6f", m.position/sim.chromosomes.lastPosition);
          cat("positions: " + paste(positions, sep = " ") + "\n");
          for (haplosome in h) {
              hasMuts = (match(m, haplosome.mutations) >= 0);
              cat(paste(asInteger(hasMuts), sep = "") + "\n");
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:1000 early() {
          p1.setSubpopulationSize(100);
      }
      
      block_4:2000 early() {
          p1.setSubpopulationSize(1000);
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000:1099 early() {
          newSize = asInteger(p1.individualCount * 1.03);
          p1.setSubpopulationSize(newSize);
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000:1099 early() {
          newSize = asInteger(round(1.03^(sim.cycle - 999) * 100));
          p1.setSubpopulationSize(newSize);
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000:2000 early() {
          if (p1.individualCount < 2000) {
              newSize = asInteger(round(1.03^(sim.cycle - 999) * 100));
              p1.setSubpopulationSize(newSize);
          }
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000: early() {
          newSize = round(1.03^(sim.cycle - 999) * 100);
          if (newSize > 2000) newSize = 2000;
          p1.setSubpopulationSize(asInteger(newSize));
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000: early() {
          newSize = asInteger(round(1.03^(sim.cycle - 999) * 100));
          if (newSize >= 2000) {
              newSize = 2000;
              community.deregisterScriptBlock(self);
          }
          p1.setSubpopulationSize(newSize);
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1500);
      }
      
      block_3:early() {
          newSize = cos((sim.cycle - 1)/100) * 500 + 1000;
          p1.setSubpopulationSize(asInteger(newSize));
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "e", -0.01);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", c(m1, m2), c(1, 1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:early() {
          meanFitness = mean(p1.cachedFitness(NULL));
          newSize = asInteger(100 * meanFitness);
          p1.setSubpopulationSize(newSize);
      }
      
      block_4:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 100);
          sim.addSubpop("p3", 1000);
          p1.setMigrationRates(c(p2, p3), c(0.2, 0.1));
          p2.setMigrationRates(c(p1, p3), c(0.8, 0.01));
      }
      
      block_3:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:100 early() {
          sim.addSubpop("p2", 100);
      }
      
      block_4:100:150 early() {
          migrationProgress = (sim.cycle - 100)/50;
          p1.setMigrationRates(p2, 0.2 * migrationProgress);
          p2.setMigrationRates(p1, 0.8 * migrationProgress);
      }
      
      block_5:1000 early() {
          sim.addSubpop("p3", 10);
      }
      
      block_6:1000:1100 early() {
          p3Progress = (sim.cycle - 1000)/100;
          p3.setSubpopulationSize(asInteger(990 * p3Progress + 10));
          p1.setMigrationRates(p3, 0.1 * p3Progress);
          p2.setMigrationRates(p3, 0.01 * p3Progress);
      }
      
      block_7:2000 early() {
          p2.setSubpopulationSize(0);
      }
      
      block_8:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:100 early() {
          sim.addSubpopSplit("p2", 100, p1);
      }
      
      block_4:100:150 early() {
          migrationProgress = (sim.cycle - 100)/50;
          p1.setMigrationRates(p2, 0.2 * migrationProgress);
          p2.setMigrationRates(p1, 0.8 * migrationProgress);
      }
      
      block_5:1000 early() {
          sim.addSubpopSplit("p3", 10, p2);
      }
      
      block_6:1000:1100 early() {
          p3Progress = (sim.cycle - 1000)/100;
          p3.setSubpopulationSize(asInteger(990 * p3Progress + 10));
          p1.setMigrationRates(p3, 0.1 * p3Progress);
          p2.setMigrationRates(p3, 0.01 * p3Progress);
      }
      
      block_7:2000 early() {
          p2.setSubpopulationSize(0);
      }
      
      block_8:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 1000);
      }
      
      block_3:1000 early() {
          sim.addSubpop("p3", 300);
          p3.setMigrationRates(c(p1, p2), c(0.75, 0.25));
      }
      
      block_4:1000 late() {
          p3.setMigrationRates(c(p1, p2), c(0.0, 0.0));
          p1.setSubpopulationSize(0);
          p2.setSubpopulationSize(0);
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("COUNT", 10);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          for (i in 0:(COUNT - 1)) sim.addSubpop(i, 500);
          subpops = sim.subpopulations;
          for (i in 1:(COUNT - 1)) subpops[i] %.% setMigrationRates(i - 1, 0.2);
          for (i in 0:(COUNT - 2)) subpops[i] %.% setMigrationRates(i + 1, 0.05);
      }
      
      block_3:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          subpopCount = 5;
          for (i in 1:subpopCount) sim.addSubpop(i, 500);
          for (i in 1:subpopCount) for (j in 1:subpopCount) if (i != j) sim.subpopulations[i - 1] %.% setMigrationRates(j, 0.05);
      }
      
      block_3:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          metapopSide = 3;
          metapopSize = metapopSide * metapopSide;
          for (i in 1:metapopSize) sim.addSubpop(i, 500);
          subpops = sim.subpopulations;
          for (x in 1:metapopSide) for (y in 1:metapopSide) {
              destID = (x - 1) + (y - 1) * metapopSide + 1;
              destSubpop = subpops[destID - 1];
              if (x > 1) destSubpop.setMigrationRates(destID - 1, 0.05);
              if (x < metapopSide) destSubpop.setMigrationRates(destID + 1, 0.05);
              if (y > 1) destSubpop.setMigrationRates(destID - metapopSide, 0.05);
              if (y < metapopSide) destSubpop.setMigrationRates(destID + metapopSide, 0.05);
          }
      }
      
      block_3:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.3);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          mSide = 10;
          for (i in 1:(mSide * mSide)) sim.addSubpop(i, 500);
          subpops = sim.subpopulations;
          for (x in 1:mSide) for (y in 1:mSide) {
              destID = (x - 1) + (y - 1) * mSide + 1;
              ds = subpops[destID - 1];
              if (x > 1) ds.setMigrationRates(destID - 1, runif(1, 0.0, 0.05));
              if (x < mSide) ds.setMigrationRates(destID + 1, runif(1, 0.0, 0.05));
              if (y > 1) ds.setMigrationRates(destID - mSide, runif(1, 0.0, 0.05));
              if (y < mSide) ds.setMigrationRates(destID + mSide, runif(1, 0.0, 0.05));
              xd = ((x - 1)/(mSide - 1)) * 0.9 + 0.05;
              yd = ((y - 1)/(mSide - 1)) * 0.9 + 0.05;
              ds.configureDisplay(c(xd, yd), 0.4);
          }
          subpops[sample(0:99, 25)] %.% setSubpopulationSize(0);
          target_subpop = sample(sim.subpopulations, 1);
          sample(target_subpop.haplosomes, 10) %.% addNewDrawnMutation(m2, 20000);
      }
      
      block_3:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeMutationRate(2.36e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 9999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", asInteger(round(7310.37086759523)));
      }
      
      block_3:73105 early() {
          p1.setSubpopulationSize(asInteger(round(14474.5460875357)));
      }
      
      block_4:76968 early() {
          sim.addSubpopSplit("p2", asInteger(round(1861.28819002769)), p1);
          p1.setMigrationRates(c(p2), c(0.0001524422112));
          p2.setMigrationRates(c(p1), c(0.0001524422112));
      }
      
      block_5:78084 early() {
          sim.addSubpopSplit("p3", asInteger(round(553.8181989)), p2);
          p2.setSubpopulationSize(asInteger(round(1032.10469573334)));
          p1.setMigrationRates(c(p2, p3), c(2.54332678e-05, 7.770583877e-06));
          p2.setMigrationRates(c(p1, p3), c(2.54332678e-05, 3.115817913e-05));
          p3.setMigrationRates(c(p1, p2), c(7.770583877e-06, 3.115817913e-05));
      }
      
      block_6:78084:79024 early() {
          t = sim.cycle - 78084;
          p2_size = round(1032.10469573334 * (1 + 0.003784324268)^t);
          p3_size = round(553.8181989 * (1 + 0.004780219543)^t);
          p2.setSubpopulationSize(asInteger(p2_size));
          p3.setSubpopulationSize(asInteger(p3_size));
      }
      
      block_7:79024 late() {
          p1.outputSample(216);
          p2.outputSample(198);
          p3.outputSample(206);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeMutationRate(2.36e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 9999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", asInteger(round(7310.37086759523)));
      }
      
      block_3:73105 early() {
          p1.setSubpopulationSize(asInteger(round(14474.5460875357)));
      }
      
      block_4:76968 early() {
          sim.addSubpopSplit("p2", asInteger(round(1861.28819002769)), p1);
          p1.setMigrationRates(c(p2), c(0.0001524422112));
          p2.setMigrationRates(c(p1), c(0.0001524422112));
      }
      
      block_5:78084 early() {
          sim.addSubpopSplit("p3", asInteger(round(553.8181989)), p2);
          p2.setSubpopulationSize(asInteger(round(1032.10469573334)));
          p1.setMigrationRates(c(p2, p3), c(2.54332678e-05, 7.770583877e-06));
          p2.setMigrationRates(c(p1, p3), c(2.54332678e-05, 3.115817913e-05));
          p3.setMigrationRates(c(p1, p2), c(7.770583877e-06, 3.115817913e-05));
      }
      
      block_6:78084:79024 early() {
          t = sim.cycle - 78084;
          p2_size = round(1032.10469573334 * (1 + 0.003784324268)^t);
          p3_size = round(553.8181989 * (1 + 0.004780219543)^t);
          p2.setSubpopulationSize(asInteger(p2_size));
          p3.setSubpopulationSize(asInteger(p3_size));
      }
      
      block_7:79024 late() {
          p1.outputSample(216);
          p2.outputSample(198);
          p3.outputSample(206);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.01);
          initializeGenomicElementType("g1", c(m1, m2), c(0.8, 0.2));
          initializeGenomicElement(g1, 0, 9999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
      }
      
      block_3:50000 early() {
          p1.setSubpopulationSize(1000);
      }
      
      block_4:55000 early() {
          p1.setSubpopulationSize(5000);
      }
      
      block_5:60000 late() {
          p1.outputSample(10);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(0.8, 0.2));
          initializeGenomicElement(g1, 0, 9999);
          initializeRecombinationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 early() {
          p1.setSubpopulationSize(100);
      }
      
      block_4:5500 early() {
          p1.setSubpopulationSize(500);
      }
      
      block_5:6000 late() {
          p1.outputSample(10);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.1, "g", -0.03, 0.2);
          initializeMutationType("m4", 0.8, "e", 0.1);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.1, "g", -0.03, 0.2);
          initializeMutationType("m4", 0.8, "e", 0.1);
          initializeGenomicElementType("g1", c(m2, m3, m4), c(2, 8, 0.1));
          initializeGenomicElementType("g2", c(m1, m3), c(9, 1));
          initializeGenomicElementType("g3", c(m1), 1);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.1, "g", -0.03, 0.2);
          initializeMutationType("m4", 0.8, "e", 0.1);
          initializeGenomicElementType("g1", c(m2, m3, m4), c(2, 8, 0.1));
          initializeGenomicElementType("g2", c(m1, m3), c(9, 1));
          initializeGenomicElementType("g3", c(m1), 1);
          base = 0;
          while (base < 100000) {
              nc_length = rdunif(1, 100, 5000);
              initializeGenomicElement(g3, base, base + nc_length - 1);
              base = base + nc_length;
              ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1;
              initializeGenomicElement(g1, base, base + ex_length - 1);
              base = base + ex_length;
              do
              {
                  in_length = asInteger(rlnorm(1, log(100), log(1.5))) + 10;
                  initializeGenomicElement(g2, base, base + in_length - 1);
                  base = base + in_length;
                  ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1;
                  initializeGenomicElement(g1, base, base + ex_length - 1);
                  base = base + ex_length;
              }
              while (runif(1) < 0.8) slimr_special__;
          }
          nc_length = rdunif(1, 100, 5000);
          initializeGenomicElement(g3, base, base + nc_length - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.1, "g", -0.03, 0.2);
          initializeMutationType("m4", 0.8, "e", 0.1);
          m1.color = "gray40";
          m2.color = "gray40";
          m3.color = "red";
          m4.color = "green";
          m1.colorSubstitution = "gray20";
          m2.colorSubstitution = "gray20";
          m3.colorSubstitution = "#550000";
          m4.colorSubstitution = "#005500";
          initializeGenomicElementType("g1", c(m2, m3, m4), c(2, 8, 0.1));
          initializeGenomicElementType("g2", c(m1, m3), c(9, 1));
          initializeGenomicElementType("g3", c(m1), 1);
          g1.color = "cornflowerblue";
          g2.color = "#00009F";
          g3.color = "black";
          base = 0;
          while (base < 100000) {
              nc_length = rdunif(1, 100, 5000);
              initializeGenomicElement(g3, base, base + nc_length - 1);
              base = base + nc_length;
              ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1;
              initializeGenomicElement(g1, base, base + ex_length - 1);
              base = base + ex_length;
              do
              {
                  in_length = asInteger(rlnorm(1, log(100), log(1.5))) + 10;
                  initializeGenomicElement(g2, base, base + in_length - 1);
                  base = base + in_length;
                  ex_length = asInteger(rlnorm(1, log(50), log(2))) + 1;
                  initializeGenomicElement(g1, base, base + ex_length - 1);
                  base = base + ex_length;
              }
              while (runif(1) < 0.8) slimr_special__;
          }
          nc_length = rdunif(1, 100, 5000);
          initializeGenomicElement(g3, base, base + nc_length - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.chromosomes.colorSubstitution = "";
          sim.addSubpop("p1", 5000);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500, 0.6);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1: early() {
          p1.setSexRatio(runif(1, 0.3, 0.7));
      }
      
      block_4:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.setSelfingRate(0.8);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.setCloningRate(0.1);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.setCloningRate(c(0.5, 0.0));
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          ends = c(sort(sample(0:99998, 999)), 99999);
          rates = runif(1000, 1e-09, 1e-07);
          initializeRecombinationRate(rates, ends);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-05);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99);
          initializeRecombinationRate(0.5);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeGeneConversion(0.2, 500, 1.0);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "g", -0.03, 0.2);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElementType("g2", c(m1, m2), c(1, 2));
          initializeChromosome(1, 100000);
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          initializeChromosome(2, 200000);
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeGenomicElement(g2, 100000, 100000 + 50000 - 1);
          initializeGenomicElement(g1, 100000 + 50000, 200000 - 1);
          initializeMutationRate(2e-07);
          initializeRecombinationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:2000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationType("m1", 1.0, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeChromosome(1, type = "H");
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(0.0);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.setCloningRate(1.0);
      }
      
      block_3:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationType("m1", 1.0, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeChromosome(1, 100000, type = "H");
          initializeGenomicElement(g1);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("X_LEN", 156040895);
          defineConstant("Y_LEN", 57227415);
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeChromosome(1, X_LEN, type = "X", symbol = "X");
          initializeGenomicElement(g1);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          initializeChromosome(2, Y_LEN, type = "Y", symbol = "Y");
          initializeGenomicElement(g1);
          initializeMutationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          ids = 1:24;
          symbols = c(1:22, "X", "Y");
          lengths = c(248956422, 242193529, 198295559, 190214555, 181538259, 170805979, 159345973, 145138636, 138394717, 133797422, 135086622, 133275309, 114364328, 107043718, 101991189, 90338345, 83257441, 80373285, 58617616, 64444167, 46709983, 50818468, 156040895, 57227415);
          types = c(rep("A", 22), "X", "Y");
          for (id in slimr_zip(ids, symbol = symbols, length = lengths, type = types)) {
              initializeChromosome(id, length, type, symbol);
              initializeMutationRate(1e-07);
              initializeRecombinationRate(1e-08);
              initializeGenomicElement(g1);
          }
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          for (id in slimr_zip(1:3, type = c("H", "W", "Y"), symbol = c("A", "U", "V"))) {
              initializeChromosome(id, 10000000, type = type, symbol = symbol);
              initializeMutationRate(1e-07);
              initializeGenomicElement(g1);
              initializeRecombinationRate(1e-08);
          }
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:20000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          for (id in slimr_zip(1:3, type = c("A", "X", "Y"))) {
              initializeChromosome(id, 1000000, type = type, symbol = type);
              initializeGenomicElement(g1);
              initializeMutationRate(1e-08);
              initializeRecombinationRate(1e-08);
          }
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:100 late() {
          sim.outputFull();
          inds = p1.sampleIndividuals(5);
          inds.outputIndividuals();
          inds.outputIndividualsToVCF();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1000:100000 late() {
          if (sim.countOfMutationsOfType(m2) == 0) {
              fixed = (sum(sim.substitutions.mutationType == m2) == 1);
              cat(ifelse(fixed, "FIXED\n", "LOST\n"));
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          defineConstant("simID", getSeed());
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          sim.outputFull(tempdir() + "slim_" + simID + ".txt");
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1000:100000 late() {
          if (sim.countOfMutationsOfType(m2) == 0) {
              fixed = (sum(sim.substitutions.mutationType == m2) == 1);
              if (fixed) {
                  cat(simID + ": FIXED\n");
                  sim.simulationFinished();
              } else {
                  cat(simID + ": LOST - RESTARTING\n");
                  sim.readFromPopulationFile(tempdir() + "slim_" + simID + ".txt");
                  setSeed(rdunif64(1));
                  target = sample(p1.haplosomes, 1);
                  target.addNewDrawnMutation(m2, 10000);
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          defineConstant("simID", getSeed());
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          sim.outputFull(tempdir() + "slim_" + simID + ".txt");
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1000: late() {
          mut = sim.mutationsOfType(m2);
          if (size(mut) == 1) {
              if (sim.mutationFrequencies(NULL, mut) > 0.1) {
                  cat(simID + ": ESTABLISHED\n");
                  community.deregisterScriptBlock(self);
              }
          } else {
              cat(simID + ": LOST - RESTARTING\n");
              sim.readFromPopulationFile(tempdir() + "slim_" + simID + ".txt");
              setSeed(rdunif64(1));
              target = sample(p1.haplosomes, 1);
              target.addNewDrawnMutation(m2, 10000);
          }
      }
      
      block_5:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1000:10000 late() {
          mut = sim.mutationsOfType(m2);
          if (size(mut) == 0) sim.simulationFinished() else if (mut.effectSize != 0.0) if (sim.mutationFrequencies(NULL, mut) >= 0.5) mut.setEffectSizeForTrait(NULL, 0.0);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-05);
          initializeMutationType("m1", 0.45, "f", 0.5);
          m1.convertToSubstitution = F;
          m1.mutationStackPolicy = "f";
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 0);
          initializeRecombinationRate(0);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100000);
      }
      
      block_3:1:10000 early() {
          counts = p1.haplosomes.countOfMutationsOfType(m1);
          freq = mean(counts > 0);
          if (freq == 1.0) {
              cat("\nTotal mutations: " + size(sim.mutations) + "\n\n");
              for (mut in sortBy(sim.mutations, "originTick")) {
                  mutFreq = mean(p1.haplosomes.containsMutations(mut));
                  cat("Origin " + mut.originTick + ": " + mutFreq + "\n");
              }
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.45, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.tag = 0;
      }
      
      block_3:1000:1100 late() {
          if (sim.cycle%%10 == 0) {
              target = sample(p1.haplosomes, 1);
              if (target.countOfMutationsOfType(m2) == 0) target.addNewDrawnMutation(m2, 10000);
          }
      }
      
      block_4:1:10000 late() {
          if (p1.tag != sim.countOfMutationsOfType(m2)) {
              if (any(sim.substitutions.mutationType == m2)) {
                  cat("Hard sweep ended in cycle " + sim.cycle + "\n");
                  sim.simulationFinished();
              } else {
                  p1.tag = sim.countOfMutationsOfType(m2);
                  cat("Cycle " + sim.cycle + ": " + p1.tag + " lineage(s)\n");
                  if ((p1.tag == 0) & (sim.cycle > 1100)) {
                      cat("Sweep failed to establish.\n");
                      sim.simulationFinished();
                  }
              }
          }
          if (all(p1.haplosomes.countOfMutationsOfType(m2) > 0)) {
              cat("Soft sweep ended in cycle " + sim.cycle + "\n");
              cat("Frequencies:\n");
              print(sim.mutationFrequencies(p1, sim.mutationsOfType(m2)));
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.1, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          gens = cumSum(rpois(10, 10));
          gens = gens + (1000 - min(gens));
          defineConstant("Z", max(gens));
          defineConstant("ADD_GENS", gens);
      }
      
      block_3:ADD_GENS late() {
          target = sample(p1.haplosomes, 1);
          mut = sim.mutationsOfType(m2);
          if (mut.size() > 0) target.addMutations(mut) else target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1:10000 late() {
          if (any(sim.substitutions.mutationType == m2)) {
              catn("Sweep completed in cycle " + sim.cycle + ".");
              sim.simulationFinished();
          } else if ((sim.countOfMutationsOfType(m2) == 0) & (sim.cycle > Z)) {
              catn("Soft sweep failed to establish.");
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 1.0, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          muts = sim.mutations;
          muts = muts[sim.mutationFrequencies(p1, muts) > 0.1];
          if (size(muts)) {
              mut = sample(muts, 1);
              mut.setEffectSizeForTrait(NULL, 0.5);
          } else {
              cat("No contender of sufficient frequency found.\n");
          }
      }
      
      block_4:1000:10000 late() {
          if (sum(sim.mutations.effectSize) == 0.0) {
              if (sum(sim.substitutions.effectSize) == 0.0) cat("Sweep mutation lost in cycle " + sim.cycle + "\n") else cat("Sweep mutation reached fixation.\n");
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          defineConstant("simID", getSeed());
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          sim.outputFull(tempdir() + "slim_" + simID + ".txt");
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1000: late() {
          mut = sim.mutationsOfType(m2);
          if (size(mut) == 1) {
              if (sim.mutationFrequencies(NULL, mut) > 0.1) {
                  cat(simID + ": ESTABLISHED - CONVERTING TO BENEFICIAL\n");
                  mut.setEffectSizeForTrait(NULL, 0.5);
                  community.deregisterScriptBlock(self);
              }
          } else {
              cat(simID + ": LOST BEFORE ESTABLISHMENT - RESTARTING\n");
              sim.readFromPopulationFile(tempdir() + "slim_" + simID + ".txt");
              setSeed(rdunif64(1));
              target = sample(p1.haplosomes, 1);
              target.addNewDrawnMutation(m2, 10000);
          }
      }
      
      block_5:1000:10000 late() {
          if (sim.countOfMutationsOfType(m2) == 0) {
              fixed = (sum(sim.substitutions.mutationType == m2) == 1);
              cat(simID + ifelse(fixed, ": FIXED\n", ": LOST\n"));
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          subpopCount = 10;
          for (i in 1:subpopCount) sim.addSubpop(i, 500);
          for (i in 2:subpopCount) sim.subpopulations[i - 1] %.% setMigrationRates(i - 1, 0.01);
          for (i in 1:(subpopCount - 1)) sim.subpopulations[i - 1] %.% setMigrationRates(i + 1, 0.2);
      }
      
      block_3:100 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:100:100000 late() {
          if (sim.countOfMutationsOfType(m2) == 0) {
              fixed = (sum(sim.substitutions.mutationType == m2) == 1);
              cat(ifelse(fixed, "FIXED\n", "LOST\n"));
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-06);
          initializeMutationType("m1", 0.5, "f", 0.05);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:6000 late() {
          s = 0.05;
          N = 1000;
          p_fix = (1 - exp(-2 * s))/(1 - exp(-4 * N * s));
          n_gens = 1000;
          mu = 1e-06;
          locus_size = 100000;
          expected = mu * locus_size * n_gens * 2 * N * p_fix;
          subs = sim.substitutions;
          actual = sum(subs.fixationTick >= 5000);
          cat("P(fix) = " + p_fix + "\n");
          cat("Expected fixations: " + expected + "\n");
          cat("Actual fixations: " + actual + "\n");
          cat("Ratio, actual/expected: " + (actual/expected) + "\n");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          mut = target.addNewDrawnMutation(m2, 10000);
          defineConstant("SWEEP", mut);
      }
      
      block_4:1000:100000 late() {
          if (!SWEEP.isSegregating) {
              cat(ifelse(SWEEP.isFixed, "FIXED\n", "LOST\n"));
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("L", 3000000);
          initializeMutationRate(1e-06);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.8, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          defineConstant("BACKGROUND", target.mutations);
          mut = target.addNewDrawnMutation(m2, asInteger(L/2));
          defineConstant("SWEEP", mut);
      }
      
      block_4:1000: late() {
          if (!SWEEP.isSegregating & !SWEEP.isFixed) stop("LOST");
      }
      
      block_5:1500 late() {
          nonSeg = BACKGROUND[!BACKGROUND.isSegregating];
          fixed = nonSeg[nonSeg.isFixed];
          lost = nonSeg[!nonSeg.isFixed];
          writeFile("fixed.txt", paste(fixed.position, sep = ", "));
          writeFile("lost.txt", paste(lost.position, sep = ", "));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[9]>
      block_init_1:initialize() {
          defineGlobal("N", 1000);
          defineGlobal("L", 10000000);
          defineGlobal("MU", 1e-07);
          defineGlobal("R", 1e-08);
          defineGlobal("S", 2.0);
          initializeSLiMOptions(keepPedigrees = T);
          initializeMutationRate(MU);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", S);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(R);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
          p1.setValue("previous_N", p1.individualCount);
          defineConstant("LOG", community.createLogFile("Ne_log.csv"));
          LOG.addCycle();
          LOG.addCustomColumn("N(t-1)", "p1.getValue('previous_N');");
          LOG.addCustomColumn("N(t)", "p1.individualCount;");
          LOG.addCustomColumn("freq", "mutTypeFrequency(m2);");
          LOG.addCustomColumn("Ne_heterozygosity", "estimateNe_Heterozygosity(p1);");
          LOG.addCustomColumn("Ne_inbreeding", "estimateNe_Inbreeding(p1);");
      }
      
      block_3:2: late() {
          LOG.logRow();
          p1.setValue("previous_N", p1.individualCount);
      }
      
      block_4:10000 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, integerDiv(L, 2));
      }
      
      block_5:20000 late() {
          sim.simulationFinished();
      }
      
      block_6:function (float)mutTypeFrequency(o<MutationType>$ mutType) {
          muts = sim.mutationsOfType(mutType);
          if (muts.size() > 0) return(sim.mutationFrequencies(NULL, muts));
          return(NULL);
      }
      
      block_7:function (float)estimateNe_Heterozygosity(o<Subpopulation>$ subpop, [No<Chromosome>$ chromosome = NULL]) {
          if (isNULL(chromosome)) {
              if (size(sim.chromosomes) == 1) chromosome = sim.chromosomes else stop("ERROR: in a multi-chrom model, a chromosome must be supplied.");
          }
          haplosomes = subpop.haplosomesForChromosomes(chromosome, includeNulls = F);
          pi = calcHeterozygosity(haplosomes);
          return(pi/(4 * MU));
      }
      
      block_8:function (integer)tabulateFecundity(o<Subpopulation>$ subpop, i$ previous_N) {
          parentIDs = subpop.individuals.pedigreeParentIDs;
          rescaledParentIDs = parentIDs - min(parentIDs);
          return(tabulate(rescaledParentIDs, previous_N - 1));
      }
      
      block_9:function (float)estimateNe_Inbreeding(o<Subpopulation>$ subpop) {
          previous_N = subpop.getValue("previous_N");
          k = tabulateFecundity(subpop, previous_N);
          return((previous_N * mean(k) - 2)/(mean(k) - 1 + var(k)/mean(k)));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("N", 1000);
          defineConstant("L", 10000000);
          defineConstant("MU", 1e-07);
          defineConstant("BINCOUNT", 100);
          initializeMutationRate(MU);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_init_2:initialize() {
          expected = 1/(1:(2 * N - 1));
          expected = expected/sum(expected);
          expected = asInteger(round(expected * 10000000));
          bins = asInteger(round(repEach(1:(2 * N - 1), expected) * (BINCOUNT/(2 * N - 1))));
          tallies = tabulate(bins, maxbin = BINCOUNT - 1);
          defineConstant("EXPECTED_SFS", tallies/sum(tallies));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", N);
      }
      
      block_4:20 * N early() {
          g1.setMutationFractions(c(m1, m2), c(1, 1e-06));
      }
      
      block_5:25 * N early() {
          g1.setMutationFractions(m1, 1);
      }
      
      block_6:1:(35 * N) late() {
          updatePlot();
      }
      
      block_7:function (void)updatePlot(void) {
          if (exists("slimgui")) {
              sfs_all = calcSFS(BINCOUNT);
              sfs_m2 = calcSFS(BINCOUNT, muts = sim.mutationsOfType(m2));
              x = seq(from = 0.0, to = 1.0, length = BINCOUNT + 1) + 0.5/BINCOUNT;
              x = x[0:(length(x) - 2)];
              plot = slimgui.createPlot("Site Frequency Spectrum", xrange = c(0, 1), yrange = c(0, 1), xlab = "Mutation frequency", ylab = "Density (sqrt-transformed)");
              plot.lines(x = x, y = sqrt(sfs_all), color = "black", lwd = 3);
              plot.lines(x = x, y = sqrt(EXPECTED_SFS), color = "chartreuse2", lwd = 2);
              plot.lines(x = x, y = sqrt(sfs_m2), color = "red", lwd = 1);
              plot.addLegend("topRight");
              plot.legendLineEntry("observed", color = "black", lwd = 3);
              plot.legendLineEntry("expected", color = "chartreuse2", lwd = 2);
              plot.legendLineEntry("m2 (sweeps)", color = "red", lwd = 2);
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(0.995, 0.005));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:2000:3999 mutationEffect(m2) {
          return(1.0);
      }
      
      block_4:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "e", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(0.99, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
          p1.setMigrationRates(p2, 0.1);
          p2.setMigrationRates(p1, 0.5);
      }
      
      block_3:mutationEffect(m2, p2) {
          return(1/effect);
      }
      
      block_4:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeMutationType("m3", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", m1, 1);
          initializeGenomicElementType("g2", m2, 1);
          initializeGenomicElementType("g3", m3, 1);
          initializeGenomicElement(g1, 0, 10000);
          initializeGenomicElement(g2, 10001, 13000);
          initializeGenomicElement(g1, 13001, 70000);
          initializeGenomicElement(g3, 70001, 73000);
          initializeGenomicElement(g1, 73001, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:mutationEffect(m3) {
          if (individual.countOfMutationsOfType(m2)) return(0.5) else return(effect);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.convertToSubstitution = F;
          initializeMutationType("m3", 0.5, "f", 0.1);
          m3.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1);
          initializeGenomicElementType("g2", m2, 1);
          initializeGenomicElementType("g3", m3, 1);
          initializeGenomicElement(g1, 0, 10000);
          initializeGenomicElement(g2, 10001, 13000);
          initializeGenomicElement(g1, 13001, 70000);
          initializeGenomicElement(g3, 70001, 73000);
          initializeGenomicElement(g1, 73001, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:mutationEffect(m3) {
          if (individual.countOfMutationsOfType(m2)) return(0.5) else return(effect);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(999, 1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:mutationEffect(m2) {
          return(1.5 - sim.mutationFrequencies(p1, mut));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(999, 1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:mutationEffect(m2) {
          return(1.0 + sim.mutationFrequencies(p1, mut));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(999, 1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:mutationEffect(m2) {
          dominance = asInteger(homozygous) * 0.5 + 0.5;
          return(1.0 + sim.mutationFrequencies(p1, mut) * dominance);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", c(m1, m2), c(0.99, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:10000 early() {
          sim.simulationFinished();
      }
      
      block_4:late() {
          p1.individuals.tagL0 = (runif(1000) < 0.5);
      }
      
      block_5:mutationEffect(m2) {
          if (individual.tagL0) return(effect) else return(1.0);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          m2.convertToSubstitution = F;
          m2.color = "red";
          initializeGenomicElementType("g1", m1, 1);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1 late() {
          target = sample(p1.haplosomes, 100);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:1: late() {
          p1.individuals.tag = 0;
          for (rep in 1:50) {
              individuals = sample(p1.individuals, 2);
              i0 = individuals[0];
              i1 = individuals[1];
              i0greenbeards = i0.countOfMutationsOfType(m2);
              i1greenbeards = i1.countOfMutationsOfType(m2);
              if (i0greenbeards & i1greenbeards) {
                  alleleSum = i0greenbeards + i1greenbeards;
                  i0.tag = i0.tag - alleleSum;
                  i1.tag = i1.tag + alleleSum * 2;
              }
          }
      }
      
      block_5:mutationEffect(m2) {
          return(1.0 + individual.tag/10);
      }
      
      block_6:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(999, 1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          m2muts = sim.mutationsOfType(m2);
          freqs = sim.mutationFrequencies(NULL, m2muts);
          for (mut in slimr_zip(m2muts, freq = freqs)) mut.setEffectSizeForTrait(NULL, 0.5 - freq);
      }
      
      block_4:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.05);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:mutation(m2) {
          mut.setDominanceForTrait(NULL, runif(1));
          return(T);
      }
      
      block_4:100000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(0.1);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m2, 1.0);
          initializeGenomicElement(g1, 0, 0);
          initializeRecombinationRate(0.0);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1:1000000 early() {
          defineGlobal("mutExists", sim.mutations.size() > 0);
      }
      
      block_4:mutation(m2) {
          if (mutExists) return(F);
          mut.setEffectSizeForTrait(NULL, runif(1, min = -1.0, max = 1.0));
          mut.setDominanceForTrait(NULL, runif(1));
          defineGlobal("mutExists", T);
          return(T);
      }
      
      block_5:late() {
          if (community.tick%%10000 != 0) return;
          plot = slimgui.createPlot("s ~ h (fixed mutations)", xrange = c(-1, 1), yrange = c(0, 1), xlab = "s (selection coefficient)", ylab = "h (dominance coefficient)", width = 400, height = 400);
          subs = sim.substitutions;
          timeToFix = subs.fixationTick - subs.originTick;
          colors = ifelse(timeToFix <= 200, "orchid", "violetred1");
          colors = ifelse(timeToFix <= 125, "cornflowerblue", colors);
          colors = ifelse(timeToFix <= 100, "chartreuse3", colors);
          colors = ifelse(timeToFix <= 75, "goldenrod1", colors);
          colors = ifelse(timeToFix <= 50, "sienna1", colors);
          colors = ifelse(timeToFix <= 35, "red", colors);
          plot.abline(v = 0.0, color = "gray");
          plot.points(x = subs.selectionCoeff, y = subs.dominance, symbol = 16, color = colors, size = 0.5, alpha = 0.3);
          plot.addLegend("topLeft", labelSize = 14);
          plot.legendTitleEntry("Ticks to fix:");
          plot.legendPointEntry("<= 35", symbol = 16, color = "red", size = 0.6);
          plot.legendPointEntry("<= 50", symbol = 16, color = "sienna1", size = 0.6);
          plot.legendPointEntry("<= 75", symbol = 16, color = "goldenrod1", size = 0.6);
          plot.legendPointEntry("<= 100", symbol = 16, color = "chartreuse3", size = 0.6);
          plot.legendPointEntry("<= 125", symbol = 16, color = "cornflowerblue", size = 0.6);
          plot.legendPointEntry("<= 200", symbol = 16, color = "orchid", size = 0.6);
          plot.legendPointEntry("> 200", symbol = 16, color = "violetred1", size = 0.6);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.setValue("FST", 0.0);
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
          p1.setMigrationRates(p2, 0.1);
          p2.setMigrationRates(p1, 0.1);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_4:mutationEffect(m2, p2) {
          return(0.2);
      }
      
      block_5:2000: early() {
          inds = sim.subpopulations.individuals;
          inds.tag = inds.countOfMutationsOfType(m2);
          for (subpop in c(p1, p2)) {
              has_m2 = (subpop.individuals.tag > 0);
              subpop.setValue("weights1", ifelse(has_m2, 2.0, 1.0));
              subpop.setValue("weights2", ifelse(has_m2, 0.5, 1.0));
          }
      }
      
      block_6:2000: mateChoice() {
          if (individual.tag > 0) return(weights * sourceSubpop.getValue("weights1")) else return(weights * sourceSubpop.getValue("weights2"));
      }
      
      block_7:10000: late() {
          FST = calcFST(p1.haplosomes, p2.haplosomes);
          sim.setValue("FST", sim.getValue("FST") + FST);
      }
      
      block_8:19999 late() {
          cat("Mean FST at equilibrium: " + (sim.getValue("FST")/10000));
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.025);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1:10001 early() {
          if (sim.cycle%%1000 == 1) {
              fixedMuts = sum(sim.substitutions.mutationType == m2);
              osize = fixedMuts * 2 + p1.individuals.countOfMutationsOfType(m2);
              catn(sim.cycle + ": Mean ornament size == " + mean(osize));
          }
      }
      
      block_4:mateChoice() {
          fixedMuts = sum(sim.substitutions.mutationType == m2);
          for (attempt in 1:5) {
              mate = sample(p1.individuals, 1, T, weights);
              osize = fixedMuts * 2 + mate.countOfMutationsOfType(m2);
              if (runif(1) < log(osize + 1) * 0.1 + attempt * 0.1) return(mate);
          }
          return(float(0));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.025);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1:10001 early() {
          fixedMuts = sum(sim.substitutions.mutationType == m2);
          inds = p1.individuals;
          osize = fixedMuts * 2 + inds.countOfMutationsOfType(m2);
          inds.tagF = log(osize + 1) * 0.1;
          if (sim.cycle%%1000 == 1) catn(sim.cycle + ": Mean ornament size == " + mean(osize));
      }
      
      block_4:mateChoice() {
          for (attempt in 1:5) {
              mate = sample(p1.individuals, 1, T, weights);
              if (runif(1) < mate.tagF + attempt * 0.1) return(mate);
          }
          return(float(0));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElementType("g2", m2, 1.0);
          initializeGenomicElement(g1, 0, 20000);
          initializeGenomicElement(g2, 20001, 21000);
          initializeGenomicElement(g1, 21001, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:10000 late() {
          cat("m1 mutation count: " + sim.countOfMutationsOfType(m1) + "\n");
          cat("m2 mutation count: " + sim.countOfMutationsOfType(m2) + "\n");
      }
      
      block_4:modifyChild(p1) {
          pollenSMuts = child.haploidGenome2.mutationsOfType(m2);
          styleSMuts1 = parent1.haploidGenome1.mutationsOfType(m2);
          styleSMuts2 = parent1.haploidGenome2.mutationsOfType(m2);
          if (identical(pollenSMuts, styleSMuts1)) if (runif(1) < 0.99) return(F);
          if (identical(pollenSMuts, styleSMuts2)) if (runif(1) < 0.99) return(F);
          return(T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", c(m1, m2), c(0.99, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          p1.individuals.tagL0 = (runif(1000) < 0.5);
      }
      
      block_3:modifyChild() {
          parentCulture = mean(c(parent1.tagL0, parent2.tagL0));
          childCulture = (runif(1) < 0.1 + 0.8 * parentCulture);
          child.tagL0 = childCulture;
          return(T);
      }
      
      block_4:mutationEffect(m2) {
          if (individual.tagL0) return(effect) else return(1.0);
      }
      
      block_5:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.5);
          m2.convertToSubstitution = F;
          initializeMutationType("m3", 0.5, "f", 0.5);
          m3.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1 late() {
          sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m2, 10000);
          sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m3, 20000);
      }
      
      block_4:modifyChild() {
          hasMutA = any(child.haplosomes.countOfMutationsOfType(m2) > 0);
          hasMutB = any(child.haplosomes.countOfMutationsOfType(m3) > 0);
          if (hasMutA & hasMutB) return(F);
          return(T);
      }
      
      block_5:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.5);
          m2.convertToSubstitution = F;
          initializeMutationType("m3", 0.5, "f", 0.5);
          m3.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1 late() {
          sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m2, 10000);
          sample(p1.haplosomes, 20) %.% addNewDrawnMutation(m3, 20000);
      }
      
      block_4:modifyChild() {
          mutACount = sum(child.haplosomes.countOfMutationsOfType(m2));
          mutBCount = sum(child.haplosomes.countOfMutationsOfType(m3));
          if ((mutACount == 2) & (mutBCount == 2)) return(F);
          return(T);
      }
      
      block_5:10000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.1);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          for (i in 0:5) sim.addSubpop(i, 500);
          for (i in 1:5) sim.subpopulations[i] %.% setMigrationRates(i - 1, 0.001);
          for (i in 0:4) sim.subpopulations[i] %.% setMigrationRates(i + 1, 0.1);
      }
      
      block_3:100 late() {
          p0.haplosomes[0:49] %.% addNewDrawnMutation(m2, 10000);
      }
      
      block_4:100:10000 late() {
          if (sim.countOfMutationsOfType(m2) == 0) {
              fixed = any(sim.substitutions.mutationType == m2);
              cat(ifelse(fixed, "FIXED\n", "LOST\n"));
              sim.simulationFinished();
          }
      }
      
      block_5:mutationEffect(m2) {
          return(1.5 - subpop.id * 0.15);
      }
      
      block_6:100:10000 modifyChild() {
          mut = sim.mutationsOfType(m2);
          if (size(mut) == 1) {
              hasMutOnChromosome1 = child.haploidGenome1.containsMutations(mut);
              hasMutOnChromosome2 = child.haploidGenome2.containsMutations(mut);
              if (hasMutOnChromosome1 & !hasMutOnChromosome2) child.haploidGenome2.addMutations(mut) else if (hasMutOnChromosome2 & !hasMutOnChromosome1) child.haploidGenome1.addMutations(mut);
          }
          return(T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:modifyChild() {
          if (parent1 == parent2) return(F);
          return(T);
      }
      
      block_4:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          p1.individuals.tagL0 = repEach(c(F, T), 250);
      }
      
      block_3:modifyChild() {
          if (parent1.tagL0 == parent2.tagL0) return(F);
          child.tagL0 = (runif(1) <= 0.5);
          return(T);
      }
      
      block_4:1: late() {
          catn("Sex ratio (M:M+F): " + mean(p1.individuals.tagL0));
      }
      
      block_5:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeTrait("trait1", "multiplicative", directFitnessEffect = T);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "e", 0.01);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:20000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeTrait("trait1", "multiplicative", directFitnessEffect = F);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "e", 0.01);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:20000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("trait1", "additive");
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "n", 0.0, 0.05);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          sim.demandPhenotype(NULL, "trait1");
          inds = p1.individuals;
          phenotype = inds.trait1;
          fitness = dnorm(phenotype, 10.0, 0.5)/dnorm(10.0, 10.0, 0.5);
          inds.fitnessScaling = fitness;
      }
      
      block_4:20000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("trait1", "additive");
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.05);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          sim.demandPhenotype(NULL, "trait1");
          inds = p1.individuals;
          phenotype = inds.trait1;
          fitness = dnorm(phenotype, 10.0, 0.5)/dnorm(10.0, 10.0, 0.5);
          inds.fitnessScaling = fitness;
      }
      
      block_4:20000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("BASELINE", 15.2);
          defineConstant("OPT", 17.16);
          defineConstant("END", 10000);
          initializeTrait("bodyLength", "additive", baselineOffset = BASELINE, individualOffsetMean = 0.0, individualOffsetSD = 0.35, effectRange = c(-0.2, 0.2), phenotypeRange = c(15.0, 19.0));
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.002));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          defineGlobal("HIST_GENS", NULL);
          defineGlobal("HIST_MEAN", NULL);
          defineGlobal("HIST_25", NULL);
          defineGlobal("HIST_75", NULL);
          defineGlobal("HIST_OFF", NULL);
      }
      
      block_3:late() {
          sim.demandPhenotype(NULL, "bodyLength");
          inds = p1.individuals;
          phenotype = inds.bodyLength;
          fitness = dnorm(phenotype, OPT, 0.5)/dnorm(OPT, OPT, 2.0);
          inds.fitnessScaling = fitness;
          if (community.tick%%10 == 1) {
              defineGlobal("HIST_GENS", c(HIST_GENS, community.tick));
              defineGlobal("HIST_MEAN", c(HIST_MEAN, mean(phenotype)));
              defineGlobal("HIST_25", c(HIST_25, quantile(phenotype, 0.25)));
              defineGlobal("HIST_75", c(HIST_75, quantile(phenotype, 0.75)));
              defineGlobal("HIST_OFF", c(HIST_OFF, sim.bodyLength.compositeOffsetH));
              plot = slimgui.createPlot("Phenotype ~ Generation", xrange = c(1, END), yrange = c(14, 18), xlab = "Generation", ylab = "Body length", width = 600, height = 200);
              plot.abline(h = BASELINE, color = "chartreuse3", lwd = 1);
              plot.abline(h = OPT, color = "cornflowerblue", lwd = 1);
              plot.lines(HIST_GENS, HIST_MEAN, color = "red", lwd = 2.0);
              plot.lines(HIST_GENS, HIST_25, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_75, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_OFF, color = "black", lwd = 1.0);
          }
      }
      
      block_4:END late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("BASELINE", 15.2);
          defineConstant("OPT", 17.16);
          defineConstant("END", 10000);
          initializeTrait("bodyLength", "additive", baselineOffset = BASELINE, individualOffsetMean = 0.0, individualOffsetSD = 0.35);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.002));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          palette = Palette(c(15.0, OPT, 18.0), c("red", "green", "blue"));
          sim.bodyLength.individualPhenotypePalette = palette;
          defineGlobal("HIST_GENS", NULL);
          defineGlobal("HIST_MEAN", NULL);
          defineGlobal("HIST_25", NULL);
          defineGlobal("HIST_75", NULL);
          defineGlobal("HIST_OFF", NULL);
          defineGlobal("HIST_H2", NULL);
      }
      
      block_3:late() {
          sim.demandPhenotype(NULL, "bodyLength");
          inds = p1.individuals;
          phenotype = inds.bodyLength;
          additive = phenotype - inds.bodyLengthOffset;
          fitness = dnorm(phenotype, OPT, 0.5)/dnorm(OPT, OPT, 2.0);
          inds.fitnessScaling = fitness;
          if (community.tick%%10 == 1) {
              defineGlobal("HIST_GENS", c(HIST_GENS, community.tick));
              defineGlobal("HIST_MEAN", c(HIST_MEAN, mean(phenotype)));
              defineGlobal("HIST_25", c(HIST_25, quantile(phenotype, 0.25)));
              defineGlobal("HIST_75", c(HIST_75, quantile(phenotype, 0.75)));
              defineGlobal("HIST_OFF", c(HIST_OFF, sim.bodyLength.compositeOffsetH));
              defineGlobal("HIST_H2", c(HIST_H2, var(additive)/var(phenotype)));
              plot = slimgui.createPlot("Phenotype ~ Generation", xrange = c(1, END), yrange = c(14, 18), xlab = "Generation", ylab = "Body length", width = 600, height = 200);
              plot.abline(h = BASELINE, color = "chartreuse3", lwd = 1);
              plot.abline(h = OPT, color = "cornflowerblue", lwd = 1);
              plot.lines(HIST_GENS, HIST_MEAN, color = "red", lwd = 2.0);
              plot.lines(HIST_GENS, HIST_25, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_75, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_OFF, color = "black", lwd = 1.0);
              plot = slimgui.createPlot("Heritability ~ Generation", xrange = c(1, END), yrange = c(0.0, 1.0), xlab = "Generation", ylab = "Heritability (h2)", width = 600, height = 200);
              plot.abline(v = sim.substitutionsOfType(m2) %.% originTick, color = "gray");
              plot.lines(HIST_GENS, HIST_H2, color = "red", lwd = 2.0);
          }
      }
      
      block_4:END late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("BASELINE", 15.2);
          defineConstant("OPT", 17.16);
          defineConstant("END", 10000);
          initializeTrait("bodyLength", "additive", baselineOffset = BASELINE, individualOffsetMean = 0.0, individualOffsetSD = 0.35);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.002));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          palette = Palette(c(15.0, OPT, 18.0), c("red", "green", "blue"));
          sim.bodyLength.individualPhenotypePalette = palette;
          defineGlobal("HIST_GENS", NULL);
          defineGlobal("HIST_MEAN", NULL);
          defineGlobal("HIST_25", NULL);
          defineGlobal("HIST_75", NULL);
          defineGlobal("HIST_NONPLASTIC", NULL);
          defineGlobal("HIST_NP_25", NULL);
          defineGlobal("HIST_NP_75", NULL);
          defineGlobal("HIST_OFF", NULL);
          defineGlobal("HIST_H2", NULL);
      }
      
      block_3:late() {
          sim.demandPhenotype(NULL, "bodyLength");
          inds = p1.individuals;
          phenotype = inds.bodyLength;
          additive = phenotype - inds.bodyLengthOffset;
          plasticity = pmax(-1.23, pmin(1.23, (OPT - additive)/2.0));
          nonplastic = phenotype;
          phenotype = nonplastic + plasticity;
          fitness = dnorm(phenotype, OPT, 0.5)/dnorm(OPT, OPT, 2.0);
          inds.fitnessScaling = fitness;
          if (community.tick%%10 == 1) {
              defineGlobal("HIST_GENS", c(HIST_GENS, community.tick));
              defineGlobal("HIST_MEAN", c(HIST_MEAN, mean(phenotype)));
              defineGlobal("HIST_25", c(HIST_25, quantile(phenotype, 0.25)));
              defineGlobal("HIST_75", c(HIST_75, quantile(phenotype, 0.75)));
              defineGlobal("HIST_NONPLASTIC", c(HIST_NONPLASTIC, mean(nonplastic)));
              defineGlobal("HIST_NP_25", c(HIST_NP_25, quantile(nonplastic, 0.25)));
              defineGlobal("HIST_NP_75", c(HIST_NP_75, quantile(nonplastic, 0.75)));
              defineGlobal("HIST_OFF", c(HIST_OFF, sim.bodyLength.compositeOffsetH));
              defineGlobal("HIST_H2", c(HIST_H2, var(additive)/var(phenotype)));
              plot = slimgui.createPlot("Phenotype ~ Generation", xrange = c(1, END), yrange = c(14, 18), xlab = "Generation", ylab = "Body length", width = 600, height = 200);
              plot.abline(h = BASELINE, color = "chartreuse3", lwd = 1);
              plot.abline(h = OPT, color = "cornflowerblue", lwd = 1);
              plot.lines(HIST_GENS, HIST_MEAN, color = "red", lwd = 2.0);
              plot.lines(HIST_GENS, HIST_25, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_75, color = "pink", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_NONPLASTIC, color = "green", lwd = 2.0);
              plot.lines(HIST_GENS, HIST_NP_25, color = "lightgreen", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_NP_75, color = "lightgreen", lwd = 1.0);
              plot.lines(HIST_GENS, HIST_OFF, color = "black", lwd = 1.0);
              plot = slimgui.createPlot("Heritability ~ Generation", xrange = c(1, END), yrange = c(0.0, 1.0), xlab = "Generation", ylab = "Heritability (h2)", width = 600, height = 200);
              plot.abline(v = sim.substitutionsOfType(m2) %.% originTick, color = "gray");
              plot.lines(HIST_GENS, HIST_H2, color = "red", lwd = 2.0);
          }
      }
      
      block_4:END late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_1:function (void)updatePlot(void) {
          if (exists("slimgui")) {
              plot = slimgui.createPlot("Adaptive Walk", xrange = c(-10, 30), yrange = c(-30, 10), xlab = "phenotype 1", ylab = "phenotype 2");
              plot.points(START1, START2, symbol = 21, color = "red", size = 3.0);
              plot.points(OPT1, OPT2, symbol = 21, color = "green", size = 3.0);
              plot.text(START1, START2, "start", size = 15, adj = c(0.5, 2.5));
              plot.text(OPT1, OPT2, "optimum", size = 15, adj = c(0.5, 2.5));
              plot.lines(HIST[, 0], HIST[, 1], "black");
              plot.points(HIST[, 0], HIST[, 1], 16, "black", size = 0.5);
          }
      }
      
      block_init_1:initialize() {
          defineConstant("START1", -5.0);
          defineConstant("START2", 5.0);
          defineConstant("OPT1", 20.0);
          defineConstant("OPT2", -20.0);
          initializeTrait("trait1", "additive", baselineOffset = START1);
          initializeTrait("trait2", "additive", baselineOffset = START2);
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "f", 0.0);
          m2.color = "red";
          m2.logMutationData(enable = T, effectSize = T);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElementType("g2", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 39999);
          initializeGenomicElement(g2, 40000, 49999);
          initializeGenomicElement(g1, 50000, 79999);
          initializeGenomicElement(g2, 80000, 89999);
          initializeGenomicElement(g1, 90000, 99999);
          initializeRecombinationRate(1e-08);
          initializeMutationRate(1e-07);
          defineConstant("QTL_mu", c(0.0, 0.0));
          defineConstant("QTL_cov", 0.25);
          defineConstant("QTL_sigma", matrix(c(1, QTL_cov, QTL_cov, 1), nrow = 2));
          catn("\nQTL DES means: ");
          print(QTL_mu);
          catn("\nQTL DES variance-covariance matrix: ");
          print(QTL_sigma);
      }
      
      block_3:1 late() {
          sim.addSubpop("p1", 500);
          defineGlobal("HIST", matrix(c(sim.traits) %.% baselineOffsetH, nrow = 1));
          updatePlot();
      }
      
      block_4:mutation(m2) {
          effects = rmvnorm(1, QTL_mu, QTL_sigma);
          mut.setEffectSizeForTrait(NULL, effects);
          return(T);
      }
      
      block_5:late() {
          sim.demandPhenotype(NULL, NULL);
          inds = sim.subpopulations.individuals;
          effects1 = 1.0 + dnorm(inds.trait1, OPT1, 15.0) * 10.0;
          effects2 = 1.0 + dnorm(inds.trait2, OPT2, 15.0) * 10.0;
          inds.fitnessScaling = effects1 * effects2;
      }
      
      block_6:1:1000000 late() {
          if (sim.cycle%%1000 != 0) return;
          inds = sim.subpopulations.individuals;
          p1_mean = mean(inds.trait1);
          p2_mean = mean(inds.trait2);
          catn();
          catn("Cycle: " + sim.cycle);
          catn("Mean phenotype 1: " + p1_mean + " (" + OPT1 + ")");
          catn("Mean phenotype 2: " + p2_mean + " (" + OPT2 + ")");
          defineGlobal("HIST", rbind(HIST, c(p1_mean, p2_mean)));
          updatePlot();
          if ((abs(p1_mean - OPT1) > 1.0) | (abs(p2_mean - OPT2) > 1.0)) return;
          m2_subs = sim.substitutionsOfType(m2);
          catn("\nfixed QTL mutations (f: e1, e2):");
          for (sub in m2_subs) catn("1.0: " + sub.trait1EffectSize + ", " + sub.trait2EffectSize);
          m2muts = sim.mutationsOfType(m2);
          m2freqs = sim.mutationFrequencies(NULL, m2muts);
          o = order(m2freqs, ascending = F);
          m2muts = m2muts[o];
          m2freqs = m2freqs[o];
          m2e1 = m2muts.trait1EffectSize;
          m2e2 = m2muts.trait2EffectSize;
          catn("\nsegregating QTL mutations (f: e1, e2):");
          for (freq in slimr_zip(m2freqs, e1 = m2e1, e2 = m2e2)) catn(freq + ": " + e1 + ", " + e2);
          ft1 = m2_subs.trait1EffectSize;
          ft2 = m2_subs.trait2EffectSize;
          cov_fixed = cov(ft1, ft2);
          catn("\nCovariance of effects among fixed QTLs: " + cov_fixed);
          catn("\nCovariance of effects specified by the QTL DES: " + QTL_cov);
          if (exists("slimgui")) {
              effectData = m2.loggedData(kind = "values", effectSize = T);
              dt1 = effectData.getValue("trait1EffectSize");
              dt2 = effectData.getValue("trait2EffectSize");
              plot = slimgui.createPlot("Effect Sizes", xrange = c(-4.0, 4.0), yrange = c(-4.0, 4.0), xlab = "trait 1 effect size", ylab = "trait 2 effect size");
              plot.segments(x1 = rep(0.0, size(dt1)), y1 = rep(0.0, size(dt2)), x2 = dt1, y2 = dt2, color = "black", lwd = 0.0, alpha = 0.2);
              plot.segments(x1 = rep(0.0, size(m2_subs)), y1 = rep(0.0, size(m2_subs)), x2 = ft1, y2 = ft2, color = "red", lwd = 1.0);
              plot.addLegend("topLeft");
              plot.legendLineEntry("drawn", "black", lwd = 2.0);
              plot.legendLineEntry("fixed", "red", lwd = 2.0);
          }
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("quant", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.15);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          cat("Phenotypes: " + sim.quant.baselineOffsetH);
      }
      
      block_3:1: late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          scale = dnorm(5.0, 5.0, 2.0);
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, 5.0, 2.0)/scale;
          if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes));
      }
      
      block_4:5000 late() {
          m2muts = sim.mutationsOfType(m2);
          freqs = sim.mutationFrequencies(NULL, m2muts);
          effects = m2muts.quantEffectSize;
          catn();
          print(cbind(freqs, effects));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("quant", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.15);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          cat("Phenotypes: " + sim.quant.baselineOffsetH);
      }
      
      block_3:1: late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          inds.fitnessScaling = 1.0 + phenotypes * 0.12;
          if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes));
      }
      
      block_4:5000 late() {
          m2muts = sim.mutationsOfType(m2);
          freqs = sim.mutationFrequencies(NULL, m2muts);
          effects = m2muts.quantEffectSize;
          catn();
          print(cbind(freqs, effects));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("quant", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.15);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          cat("Phenotypes: " + sim.quant.baselineOffsetH);
      }
      
      block_3:1: late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          scale = dnorm(0.0, 0.0, 2.0);
          inds.fitnessScaling = 1.5 - dnorm(phenotypes, 0.0, 2.0)/scale;
          if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes));
      }
      
      block_4:5000 late() {
          m2muts = sim.mutationsOfType(m2);
          freqs = sim.mutationFrequencies(NULL, m2muts);
          effects = m2muts.quantEffectSize;
          catn();
          print(cbind(freqs, effects));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeTrait("quant", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.15);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
      }
      
      block_3:10000 late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          cat("Phenotypes: " + mean(phenotypes));
      }
      
      block_4:10001: late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          inds.fitnessScaling = ifelse(phenotypes < 0.0, 0.0, 1.0);
          if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes));
      }
      
      block_5:15000 late() {
          m2muts = sim.mutationsOfType(m2);
          freqs = sim.mutationFrequencies(NULL, m2muts);
          effects = m2muts.quantEffectSize;
          catn();
          print(cbind(freqs, effects));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("COMP", T);
          initializeTrait("quant", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.15);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          cat("Phenotypes: " + sim.quant.baselineOffsetH);
      }
      
      block_3:1:5000 late() {
          sim.demandPhenotype(NULL, "quant");
          inds = sim.subpopulations.individuals;
          phenotypes = inds.quant;
          stabilizing = dnorm(phenotypes, 5.0, 2.0)/dnorm(5.0, 5.0, 2.0);
          competition = sapply(phenotypes, "sum(dnorm(phenotypes, applyValue, 0.3));");
          competition = 1.0 - (competition/size(inds))/dnorm(0.0, 0.0, 0.3);
          inds.fitnessScaling = 1.0 + stabilizing * (COMP %?% competition %else% 1.0);
          if (sim.cycle%%10 == 0) cat(", " + mean(phenotypes));
          if (exists("slimgui")) {
              x1 = -2;
              x2 = 12;
              step = 0.5;
              centers = seq(from = x1, to = x2 + step * 0.01, by = step);
              breaks = seq(from = x1 - step/2, to = x2 + step * 0.51, by = step);
              intervals = findInterval(phenotypes, breaks, allInside = T);
              counts = tabulate(intervals, length(centers) - 1);
              density = counts/max(counts);
              plot_pheno = slimgui.createPlot("Phenotypic Distribution", xrange = c(-0.5, 10.5), yrange = c(-0.05, 1.05), xlab = "Phenotypic trait value", ylab = "Relative density", width = 500, height = 250);
              plot_pheno.axis(1, at = c(0, 5, 10));
              plot_pheno.abline(v = 5.0, color = "cornflowerblue", lwd = 2);
              plot_pheno.lines(centers, density, lwd = 2);
              pheno_vals = seq(-2, 12, by = 0.1);
              stabilizing = dnorm(pheno_vals, 5.0, 2.0)/dnorm(5.0, 5.0, 2.0);
              competition = sapply(pheno_vals, "sum(dnorm(phenotypes, applyValue, 0.3));");
              competition = 1.0 - (competition/size(inds))/dnorm(0.0, 0.0, 0.3);
              fitness = 1.0 + stabilizing * (COMP %?% competition %else% 1.0);
              plot_fit = slimgui.createPlot("Fitness Function", xrange = c(-0.5, 10.5), yrange = c(0.95, 2.05), xlab = "Phenotypic trait value", ylab = "Fitness", width = 500, height = 250);
              plot_fit.axis(1, at = c(0, 5, 10));
              plot_fit.abline(v = 5.0, color = "cornflowerblue", lwd = 2);
              plot_fit.lines(pheno_vals, fitness, lwd = 2);
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeTrait("popgen", "multiplicative", directFitnessEffect = T);
          initializeTrait("quantgen", "additive", directFitnessEffect = F);
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.02);
          initializeMutationType("m3", 0.4, "e", 0.1);
          initializeMutationType("m4", 0.1, "g", -0.01, 0.2);
          m2.setEffectSizeDistributionForTrait("popgen", "f", 0.0);
          c(m3, m4) %.% setEffectSizeDistributionForTrait("quantgen", "f", 0.0);
          initializeGenomicElementType("g1", 1:4, c(1.0, 0.001, 1e-04, 0.1));
          initializeChromosome(1, 1000000);
          initializeGenomicElement(g1);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
          c(m1, m2, m3, m4) %.% color = c("yellow", "cornflowerblue", "chartreuse3", "red");
          c(m1, m2, m3, m4) %.% colorSubstitution = c(m1, m2, m3, m4) %.% color;
          sim.chromosome.colorSubstitution = "";
          log = community.createLogFile(writeTempFile("pheno", ".csv", ""), append = T);
          log.addTick();
          log.addCustomColumn("quantgen", "mean(p1.individuals.quantgen);");
          defineConstant("LOG", log);
      }
      
      block_3:1:10000 late() {
          sim.demandPhenotype(NULL, "quantgen");
          inds = sim.subpopulations.individuals;
          effects = 0.1 + dnorm(inds.quantgen, 1.0, 0.5);
          inds.fitnessScaling = effects;
          LOG.logRow();
          if (exists("slimgui")) {
              ticks = slimgui.logFileData(LOG, "tick");
              pheno = slimgui.logFileData(LOG, "quantgen");
              plot = slimgui.createPlot("Pheno", xrange = c(1, self.end), yrange = c(0.0, 1.0), xlab = "tick", ylab = "phenotype", width = 800, height = 300);
              plot.lines(ticks, pheno, color = "black", lwd = 2.0);
              del = sim.substitutionsOfType(m4);
              y1 = runif(length(del), max = 0.9);
              y2 = y1 + 0.1;
              plot.rects(del.originTick, y1, del.fixationTick, y2, color = "red", border = "none", alpha = 0.1);
              ben = sim.substitutionsOfType(m3);
              y1 = runif(length(ben), max = 0.9);
              y2 = y1 + 0.1;
              plot.rects(ben.originTick, y1, ben.fixationTick, y2, color = "chartreuse3", border = "none", alpha = 0.2);
              quant = sim.substitutionsOfType(m2);
              plot.abline(v = quant.fixationTick, color = "cornflowerblue");
              plot.addLegend("topLeft");
              plot.legendLineEntry("phenotype", "black", lwd = 2.0);
              plot.legendSwatchEntry("beneficial", rgb2color(c(0.86, 0.96, 0.78)));
              plot.legendSwatchEntry("deleterious", rgb2color(c(1.0, 0.89, 0.89)));
              plot.legendLineEntry("QTL fixation", "cornflowerblue");
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTrait("severity", "logistic", baselineOffset = -1.5, individualOffsetMean = 0.0, individualOffsetSD = 0.3);
          initializeTrait("pleiotropy", "multiplicative", directFitnessEffect = T);
          initializeMutationType("m1", 0.0);
          m1.setEffectSizeDistributionForTrait("severity", "n", 0.0, 0.05);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeChromosome(1, 1000000);
          initializeGenomicElement(g1);
          initializeMutationRate(1e-10);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:mutation(m1) {
          mut.setEffectSizeForTrait("pleiotropy", runif(1, -0.5, 0.5));
          mut.setDominanceForTrait("pleiotropy", runif(1));
          return(T);
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 500);
          log = community.createLogFile(writeTempFile("PRS", ".csv", ""), append = T);
          log.addTick();
          log.addMeanSDColumns("severity", "p1.individuals.severity;");
          defineConstant("LOG", log);
      }
      
      block_4:1:100000 late() {
          sim.demandPhenotype(NULL, "severity");
          inds = sim.subpopulations.individuals;
          inds.fitnessScaling = 1.0 - inds.severity;
          if (exists("slimgui") & (community.tick%%50 == 0)) {
              LOG.logRow();
              ticks = slimgui.logFileData(LOG, "tick");
              sev_mean = slimgui.logFileData(LOG, "severity_mean");
              sev_sd = slimgui.logFileData(LOG, "severity_sd");
              plot = slimgui.createPlot("Severity", xrange = c(1, self.end), yrange = c(0.0, 1.0), xlab = "tick", ylab = "severity", width = 800, height = 300);
              plot.lines(ticks, sev_mean, color = "red", lwd = 2.0);
              plot.lines(ticks, sev_mean + sev_sd, color = "hotpink", alpha = 0.2);
              plot.lines(ticks, sev_mean - sev_sd, color = "hotpink", alpha = 0.25);
              plot = slimgui.createPlot("Effect sizes", xrange = c(-0.25, 0.25), yrange = c(-0.5, 0.5), xlab = "severity effect", ylab = "pleiotropy effect", width = 400, height = 400);
              plot.abline(h = 0.0, color = "black");
              plot.abline(v = 0.0, color = "black");
              subs = sim.substitutions;
              if (size(subs) > 0) {
                  plot.points(subs.severityEffectSize, subs.pleiotropyEffectSize, symbol = 16, color = "red", size = 0.5, alpha = 0.5);
                  plot.abline(v = mean(subs.severityEffectSize), color = "cornflowerblue");
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSex();
          initializeTrait("plumage", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.1) %.% color = "red";
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          defineConstant("LOG", community.createLogFile("log.txt"));
          LOG.addTick();
          LOG.addSuppliedColumn("plumage");
      }
      
      block_3:1:20000 late() {
          males = p1.subsetIndividuals(sex = "M");
          males.demandPhenotypeForIndividuals("plumage");
          plumage = pmax(0.0, males.plumage);
          plumageBenefit = 5.0 * sqrt(plumage);
          plumageCost = -1.5 * plumage;
          males.fitnessScaling = pmax(1e-05, plumageBenefit + plumageCost);
          LOG.setSuppliedValue("plumage", mean(plumage));
          LOG.logRow();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("OPT1_M", 11.0);
          defineConstant("OPT1_F", 4.5);
          defineConstant("OPT2_M", 12.0);
          defineConstant("OPT2_F", 2.0);
          defineConstant("SIGMA_S", 0.5);
          defineConstant("SSSCALE", 0.5);
          defineConstant("T_SHIFT", 5000);
          defineConstant("T_END", 30000);
          initializeSex();
          initializeTrait("unbiased", "a", c(8.0, 3.0), individualOffsetSD = 2.0);
          initializeTrait("sexBiased", "a", 3.0, individualOffsetSD = 2.0);
          initializeMutationType("m1", NAN);
          initializeMutationType("m2", NAN);
          m1.setEffectSizeDistributionForTrait("unbiased", "n", 0.0, 0.05);
          m2.setEffectSizeDistributionForTrait("sexBiased", "n", 0.0, 0.05);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 1.0));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeRecombinationRate(1e-08);
          initializeMutationRate(1e-07);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 1000);
          defineConstant("LOG", community.createLogFile("log.csv"));
          LOG.addTick();
          LOG.addSuppliedColumn("unbiased");
          LOG.addSuppliedColumn("sexBiased");
          LOG.addSuppliedColumn("sizeM");
          LOG.addSuppliedColumn("sizeF");
      }
      
      block_3:late() {
          OPT_M = (community.tick < T_SHIFT) %?% OPT1_M %else% OPT2_M;
          OPT_F = (community.tick < T_SHIFT) %?% OPT1_F %else% OPT2_F;
          sim.demandPhenotype(NULL, NULL);
          males = sim.subpopulations.subsetIndividuals(sex = "M");
          sizeM = males.unbiased + males.sexBiased;
          males.fitnessScaling = dnorm(sizeM, OPT_M, SIGMA_S);
          females = sim.subpopulations.subsetIndividuals(sex = "F");
          sizeF = females.unbiased + SSSCALE * females.sexBiased;
          females.fitnessScaling = dnorm(sizeF, OPT_F, SIGMA_S);
          if (exists("slimgui") & (community.tick%%10 == 0)) {
              inds = sim.subpopulations.individuals;
              LOG.setSuppliedValue("unbiased", mean(inds.unbiased));
              LOG.setSuppliedValue("sexBiased", mean(inds.sexBiased));
              LOG.setSuppliedValue("sizeM", mean(sizeM));
              LOG.setSuppliedValue("sizeF", mean(sizeF));
              LOG.logRow();
              plot = slimgui.createPlot("trait evolution", xrange = c(1, T_END), yrange = c(0, 15), xlab = "tick", ylab = "mean value", width = 800, height = 300);
              plot.abline(v = T_SHIFT, color = "black");
              plot.lines(c(1, T_SHIFT), c(OPT1_M, OPT1_M), "lightskyblue");
              plot.lines(c(T_SHIFT, T_END), c(OPT2_M, OPT2_M), "lightskyblue");
              plot.lines(c(1, T_SHIFT), c(OPT1_F, OPT1_F), "lightpink");
              plot.lines(c(T_SHIFT, T_END), c(OPT2_F, OPT2_F), "lightpink");
              t = slimgui.logFileData(LOG, "tick");
              plot.lines(t, slimgui.logFileData(LOG, "unbiased"), "chartreuse3", lwd = 2.0);
              plot.lines(t, slimgui.logFileData(LOG, "sexBiased"), "goldenrod1", lwd = 2.0);
              plot.lines(t, slimgui.logFileData(LOG, "sizeM"), "cornflowerblue", lwd = 2.0);
              plot.lines(t, slimgui.logFileData(LOG, "sizeF"), "indianred1", lwd = 2.0);
              plot.addLegend("topLeft");
              plot.legendLineEntry("optimum (M)", "lightskyblue");
              plot.legendLineEntry("optimum (F)", "lightpink");
              plot.legendLineEntry("unbiased", "chartreuse3", lwd = 2.0);
              plot.legendLineEntry("sexBiased", "goldenrod1", lwd = 2.0);
              plot.legendLineEntry("sizeM", "cornflowerblue", lwd = 2.0);
              plot.legendLineEntry("sizeF", "indianred1", lwd = 2.0);
          }
      }
      
      block_4:T_END late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("M_RATE", 0.01);
          defineConstant("M_VAR", 0.01);
          defineConstant("M_SD", sqrt(M_VAR));
          defineConstant("S_VAR", 100.0);
          defineConstant("S_SD", sqrt(S_VAR));
          defineConstant("E_VAR", 1.0);
          defineConstant("E_SD", sqrt(E_VAR));
          defineConstant("N", 2000);
          defineConstant("N_LOCI", 16);
          defineConstant("VA_EXP", expectedVA(N_LOCI, S_VAR, E_VAR, M_RATE, M_VAR, N));
          initializeSex();
          t = initializeTrait("trait1", "additive", individualOffsetSD = E_SD);
          t.mutationEffectPalette = Palette(c(-4, 4), c("red", "yellow", "green3"));
          initializeChromosome(1, type = "A");
          initializeMutationType("m1", NAN, "n", 0.0, M_SD);
          m1.mutationStackPolicy = "a";
          m1.setDefaultHemizygousDominanceForTrait(NULL, 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, N_LOCI - 1);
          initializeMutationRate(M_RATE);
          initializeRecombinationRate(0.5);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
          defineConstant("LOG", community.createLogFile("./log.csv"));
          LOG.addTick();
          LOG.addCustomColumn("VA", "calcVA();");
          LOG.addCustomColumn("VD", "calcVD();");
          LOG.addCustomColumn("VG", "calcVG();");
          LOG.addCustomColumn("VP", "calcVP();");
      }
      
      block_3:1:5000 late() {
          sim.demandPhenotype(NULL, NULL);
          phenotypes = p1.individuals.trait1;
          p1.individuals.fitnessScaling = dnorm(phenotypes, 0.0, S_SD);
      }
      
      block_4:seq(from = 10, to = 5000, by = 10) late() {
          LOG.logRow();
          plot = slimgui.createPlot("Evolution of variance under CoA", xrange = c(0, 5000), yrange = c(0.0, 2.0 * VA_EXP), xlab = "tick", ylab = "variance", width = 800, height = 300);
          plot.abline(h = VA_EXP, color = "darkgray", lwd = 2.0);
          ticks = slimgui.logFileData(LOG, "tick");
          logVA = slimgui.logFileData(LOG, "VA");
          logVD = slimgui.logFileData(LOG, "VD");
          logVG = slimgui.logFileData(LOG, "VG");
          logVP = slimgui.logFileData(LOG, "VP");
          logVE = logVP - logVG;
          plot.points(x = ticks, y = logVA, symbol = 16, color = "red", size = 0.6);
          plot.points(x = ticks, y = logVD, symbol = 16, color = "gold1", size = 0.3);
          plot.points(x = ticks, y = logVG, symbol = 16, color = "black", size = 0.3);
          plot.points(x = ticks, y = logVP, symbol = 16, color = "cornflowerblue", size = 0.3);
          plot.points(x = ticks, y = logVE, symbol = 16, color = "chartreuse3", size = 0.3);
          plot.addLegend("topLeft");
          plot.legendLineEntry("VA (expected)", color = "darkgray", lwd = 2.0);
          plot.legendPointEntry("VA", symbol = 16, color = "red", size = 0.6);
          plot.legendPointEntry("VD", symbol = 16, color = "gold1", size = 0.3);
          plot.legendPointEntry("VG", symbol = 16, color = "black", size = 0.3);
          plot.legendPointEntry("VP", symbol = 16, color = "cornflowerblue", size = 0.3);
          plot.legendPointEntry("VE", symbol = 16, color = "chartreuse3", size = 0.3);
      }
      
      block_5:function (float)expectedVA(i$ loci, f$ s_var, f$ e_var, f$ m_rate, f$ m_var, i$ n) {
          se_var = s_var + e_var;
          return(loci * (sqrt(se_var^2/(4 * n^2) + 4 * m_rate * m_var * se_var) - se_var/(2 * n)));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("L", 200);
          defineConstant("A", 0.01);
          initializeTrait("trait", "a", baselineOffset = -A * L * 2, individualOffsetSD = 1.0, substitutionAccumulation = F);
          initializeMutationType("m1", NAN, "f", 2 * A);
          m1.convertToSubstitution = F;
          m1.mutationStackPolicy = "l";
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeMutationRate(1e-05);
          initializeRecombinationRate(0.5);
      }
      
      block_2:mutation(m1) {
          if (size(originalMuts)) return(NULL);
          return(MUTS[mut.position]);
      }
      
      block_3:1 late() {
          sim.addSubpop("p1", 5000);
          canonical_muts = sim.chromosome.createMutation(m1, seqLen(L));
          defineConstant("MUTS", canonical_muts);
          for (h in p1.individuals.haplosomes) h.addMutations(MUTS[runif(L) < 0.5]);
      }
      
      block_4:1:1000 late() {
          sim.demandPhenotype(NULL, "trait");
          inds = p1.individuals;
          inds.fitnessScaling = dnorm(inds.trait, 2.0, 1.0);
          catn(community.tick + " : " + mean(inds.trait));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("L", 200);
          defineConstant("A", 0.01);
          initializeTrait("trait", "a", individualOffsetSD = 1.0, substitutionAccumulation = F);
          initializeMutationType("m1", NAN, "f", -A);
          initializeMutationType("m2", NAN, "f", +A);
          c(m1, m2) %.% convertToSubstitution = F;
          c(m1, m2) %.% mutationStackGroup = 1;
          c(m1, m2) %.% mutationStackPolicy = "l";
          c(m1, m2) %.% color = c("red", "cornflowerblue");
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeMutationRate(1e-05);
          initializeRecombinationRate(0.5);
      }
      
      block_2:mutation(m1) {
          if (size(originalMuts)) return(NULL);
          return((rdunif(1) == 0) %?% MMINUS[mut.position] %else% MPLUS[mut.position]);
      }
      
      block_3:1 late() {
          sim.addSubpop("p1", 5000);
          chr = sim.chromosome;
          defineConstant("MMINUS", chr.createMutation(m1, seqLen(L)));
          defineConstant("MPLUS", chr.createMutation(m2, seqLen(L)));
          for (h in p1.individuals.haplosomes) {
              plus_minus = ifelse(rdunif(L) == 0, MMINUS, MPLUS);
              half_empty = plus_minus[rdunif(L) == 1];
              h.addMutations(half_empty);
          }
      }
      
      block_4:1:1000 late() {
          sim.demandPhenotype(NULL, "trait");
          inds = p1.individuals;
          inds.fitnessScaling = dnorm(inds.trait, 2.0, 1.0);
          catn(community.tick + " : " + mean(inds.trait));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeSLiMOptions(keepPedigrees = T);
          initializeMutationRate(1e-05);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:mateChoice() {
          return(weights * (individual.relatedness(sourceSubpop.individuals) + 0.01));
      }
      
      block_4:1000 late() {
          heterozygosity = calcHeterozygosity(p1.haplosomes);
          cat("Mean heterozygosity = " + heterozygosity + "\n");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", -0.005);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:mutationEffect(m2) {
          if (runif(1) < effect) return(1.0) else return(0.0);
      }
      
      block_4:10000 late() {
          sim.outputMutations(sim.mutationsOfType(m2));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          sim.subpopulations.individuals.tagL0 = F;
          sample(sim.subpopulations.individuals, 100) %.% tagL0 = T;
      }
      
      block_4:fitnessEffect() {
          if (individual.tagL0) return(0.0) else return(1.0);
      }
      
      block_5:10000 late() {
          sim.outputFull();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          sample(sim.subpopulations.individuals, 100) %.% fitnessScaling = 0.0;
      }
      
      block_4:10000 late() {
          sim.outputFull();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:20000 late() {
          p1.outputMSSample(2000, replace = F, filePath = "ms.txt");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 1000);
          lines = readFile("ms.txt");
          index = 0;
          while (lines[index] != "//") index = index + 1;
          index = index + 1;
          if (index + 2 + p1.individualCount * 2 > size(lines)) stop("File is too short; terminating.");
          segsitesLine = lines[index];
          index = index + 1;
          parts = strsplit(segsitesLine);
          if (size(parts) != 2) stop("Malformed segsites.");
          if (parts[0] != "segsites:") stop("Missing segsites.");
          segsites = asInteger(parts[1]);
          positionsLine = lines[index];
          index = index + 1;
          parts = strsplit(positionsLine);
          if (size(parts) != segsites + 1) stop("Malformed positions.");
          if (parts[0] != "positions:") stop("Missing positions.");
          positions = asFloat(parts[1:(size(parts) - 1)]);
          L = sim.chromosome.lastPosition;
          intPositions = asInteger(round(positions * L));
          muts = sim.chromosome.createMutation(m1, intPositions);
          for (g in p1.haplosomes) {
              f = asLogical(asInteger(strsplit(lines[index], "")));
              index = index + 1;
              g.addMutations(muts[f]);
          }
          community.tick = 20000;
          sim.cycle = 20000;
      }
      
      block_3:30000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("L", 1000000);
          defineConstant("INV_LENGTH", 500000);
          defineConstant("INV_START", asInteger(L/2 - INV_LENGTH/2));
          defineConstant("INV_END", INV_START + INV_LENGTH - 1);
          defineConstant("N", 500);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.5, "f", 0.0);
          c(m2, m3) %.% convertToSubstitution = T;
          c(m2, m3) %.% color = "red";
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
          inverted = sample(p1.haplosomes, 100);
          inverted.addNewDrawnMutation(m2, INV_START);
          inverted.addNewDrawnMutation(m3, INV_END);
      }
      
      block_3:mutationEffect(m2) {
          f = sim.mutationFrequencies(NULL, mut);
          return(1.0 - (f - 0.5) * 0.2);
      }
      
      block_4:5000 late() {
          sim.outputFixedMutations();
          pos = sim.substitutions.position;
          catn(sum((pos >= INV_START) & (pos < INV_END)) + " inside.");
          catn(sum((pos < INV_START) | (pos >= INV_END)) + " outside.");
      }
      
      block_5:recombination() {
          gm1 = haplosome1.containsMarkerMutation(m2, INV_START);
          gm2 = haplosome2.containsMarkerMutation(m2, INV_START);
          if (!(gm1 | gm2)) {
              return(F);
          }
          inInv = (breakpoints > INV_START) & (breakpoints <= INV_END);
          if (sum(inInv)%%2 == 0) {
              return(F);
          }
          if (gm1 & gm2) {
              left = (breakpoints == INV_START);
              right = (breakpoints == INV_END + 1);
              breakpoints = sort(c(breakpoints[!(left | right)], c(INV_START, INV_END + 1)[c(sum(left) == 0, sum(right) == 0)]));
              return(T);
          } else {
              breakpoints = sim.chromosomes.drawBreakpoints(individual);
          }
          return(T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(mu);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 999999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
      }
      
      block_3:1000 late() {
          cat(sim.mutations.size() + "\n");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("Z", 1000000000);
          defineConstant("I", 1000000);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.0);
          initializeMutationType("m3", 0.5, "f", 0.0);
          initializeMutationType("m4", 0.5, "e", 0.5);
          c(m1, m2, m3, m4) %.% color = c("red", "green", "blue", "white");
          c(m1, m2, m3) %.% convertToSubstitution = F;
          initializeGenomicElementType("g1", m4, 1.0);
          initializeGenomicElement(g1, 0, Z);
          initializeMutationRate(0);
          initializeRecombinationRate(1e-09);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
          sim.addSubpop("p3", 500);
          positions = seq(from = 0, to = Z, by = I);
          defineConstant("M", size(positions));
          catn("Modeling " + M + " ancestry markers.");
          for (subpop in slimr_zip(c(p1, p2, p3), muttype = c(m1, m2, m3), symbol = c("M1", "M2", "M3"))) {
              haplosomes = subpop.haplosomes;
              muts = haplosomes.addNewDrawnMutation(muttype, positions);
              defineConstant(symbol, muts);
              mut = haplosomes.addNewDrawnMutation(m4, integerDiv(Z, 2));
              catn("Beneficial mutation: s == " + mut.effectSize);
          }
          p1.setMigrationRates(p2, 0.01);
          p2.setMigrationRates(p3, 0.01);
          p3.setMigrationRates(p1, 0.01);
      }
      
      block_3::100000 late() {
          if (exists("slimgui")) {
              plot = slimgui.createPlot("Local ancestry", c(0, 1), c(0, 1), xlab = "Position", ylab = "Ancestry fraction", width = 700, height = 250);
              plot.addLegend(labelSize = 14, graphicsWidth = 20);
              plot.legendLineEntry("p1 ancestry", "red", lwd = 3);
              plot.legendLineEntry("p2 ancestry", "green", lwd = 3);
              plot.legendLineEntry("p3 ancestry", "blue", lwd = 3);
              plot.abline(v = 0.5, color = "black", lwd = 2);
              for (col in slimr_zip(c(m1, m2, m3) %.% color, symbol = c("M1", "M2", "M3"))) {
                  mutlist = executeLambda(symbol + ";");
                  freqs = sim.mutationFrequencies(NULL, mutlist);
                  plot.lines(seq(0, 1, length = size(freqs)), freqs, color = col, lwd = 3);
                  plot.abline(h = mean(freqs), color = col);
              }
          }
          if (sim.countOfMutationsOfType(m4) == 0) sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          if (fileExists("/usr/bin/Rscript")) defineConstant("RSCRIPT", "/usr/bin/Rscript") else if (fileExists("/usr/local/bin/Rscript")) defineConstant("RSCRIPT", "/usr/local/bin/Rscript") else stop("Couldn't find Rscript.");
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 5000);
          sim.setValue("fixed", NULL);
          defineConstant("pngPath", writeTempFile("plot_", ".png", ""));
          if (exists("slimgui")) slimgui.openDocument(pngPath);
      }
      
      block_3:1: early() {
          if (sim.cycle%%10 == 0) {
              count = sim.substitutions.size();
              sim.setValue("fixed", c(sim.getValue("fixed"), count));
          }
          if (sim.cycle%%1000 != 0) return;
          y = sim.getValue("fixed");
          rstr = paste("{", "x = (1:" + size(y) + ") * 10", "y = c(" + paste(y, sep = ", ") + ")", "png(width=4, height=4, units=\"in\", res=72, file=\"" + pngPath + "\")", "par(mar=c(4.0, 4.0, 1.5, 1.5))", "plot(x=x, y=y, xlim=c(0, 50000), ylim=c(0, 500), type=\"l\",", "xlab=\"Generation\", ylab=\"Fixed mutations\", cex.axis=0.95,", "cex.lab=1.2, mgp=c(2.5, 0.7, 0), col=\"red\", lwd=2,", "xaxp=c(0, 50000, 2))", "box()", "dev.off()", "}", sep = "\n");
          scriptPath = writeTempFile("plot_", ".R", rstr);
          system(RSCRIPT, args = scriptPath);
          deleteFile(scriptPath);
      }
      
      block_4:50000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationType("m1", 0.5, "f", -0.01);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          ends = c(20000, 30000, 70000, 90000, 99999);
          densities = c(1e-09, 2e-08, 1e-09, 5e-08, 1e-09);
          initializeMutationRate(densities, ends);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:200000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("L", 1000000);
          defineConstant("msatCount", 10);
          defineConstant("msatMu", 1e-04);
          defineConstant("msatUnique", T);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
          initializeMutationType("m2", 0.5, "f", 0.0);
          m2.convertToSubstitution = F;
          m2.color = "#900090";
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          haplosomes = sim.subpopulations.haplosomes;
          positions = rdunif(msatCount, 0, L - 1);
          repeats = rpois(msatCount, 20) + 5;
          for (msatIndex in 0:(msatCount - 1)) {
              pos = positions[msatIndex];
              mut = haplosomes.addNewDrawnMutation(m2, pos);
              mut.tag = repeats[msatIndex];
          }
          defineConstant("msatPositions", positions);
      }
      
      block_3:modifyChild() {
          for (haplosome in child.haplosomes) {
              mutCount = rpois(1, msatMu * msatCount);
              if (mutCount) {
                  mutSites = sample(msatPositions, mutCount);
                  msats = haplosome.mutationsOfType(m2);
                  for (mutSite in mutSites) {
                      msat = msats[msats.position == mutSite];
                      repeats = msat.tag;
                      repeats = repeats + (rdunif(1, 0, 1) * 2 - 1);
                      if (repeats < 5) next;
                      if (msatUnique) {
                          all_msats = sim.mutationsOfType(m2);
                          msatsAtSite = all_msats[all_msats.position == mutSite];
                          matchingMut = msatsAtSite[msatsAtSite.tag == repeats];
                          if (matchingMut.size() == 1) {
                            haplosome.removeMutations(msat);
                            haplosome.addMutations(matchingMut);
                            next;
                          }
                      }
                      haplosome.removeMutations(msat);
                      msat = haplosome.addNewDrawnMutation(m2, mutSite);
                      msat.tag = repeats;
                  }
              }
          }
          return(T);
      }
      
      block_4:10000 late() {
          all_msats = sim.mutationsOfType(m2);
          for (pos in sort(msatPositions)) {
              catn("Microsatellite at " + pos + ":");
              msatsAtPos = all_msats[all_msats.position == pos];
              for (msat in sortBy(msatsAtPos, "tag")) catn("   variant with " + msat.tag + " repeats: " + sim.mutationFrequencies(NULL, msat));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("L", 1000000);
          defineConstant("teInitialCount", 100);
          defineConstant("teJumpP", 1e-04);
          defineConstant("teDisableP", 5e-05);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
          initializeMutationType("m2", 0.5, "f", 0.0);
          m2.convertToSubstitution = F;
          m2.color = "#FF0000";
          initializeMutationType("m3", 0.5, "f", 0.0);
          m3.convertToSubstitution = F;
          m3.color = "#700000";
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          sim.tag = 0;
          haplosomes = sim.subpopulations.haplosomes;
          positions = rdunif(teInitialCount, 0, L - 1);
          for (teIndex in 0:(teInitialCount - 1)) {
              pos = positions[teIndex];
              mut = haplosomes.addNewDrawnMutation(m2, pos);
              mut.tag = sim.tag;
              sim.tag = sim.tag + 1;
          }
      }
      
      block_3:modifyChild() {
          for (haplosome in child.haplosomes) {
              tes = haplosome.mutationsOfType(m2);
              teCount = tes.size();
              mutatedCount = teCount %?% rpois(1, teCount * teDisableP) %else% 0;
              if (mutatedCount) {
                  mutatedTEs = sample(tes, mutatedCount);
                  for (te in mutatedTEs) {
                      all_disabledTEs = sim.mutationsOfType(m3);
                      disabledTE = all_disabledTEs[all_disabledTEs.tag == te.tag];
                      if (size(disabledTE)) {
                          haplosome.removeMutations(te);
                          haplosome.addMutations(disabledTE);
                          next;
                      }
                      haplosome.removeMutations(te);
                      disabledTE = haplosome.addNewDrawnMutation(m3, te.position);
                      disabledTE.tag = te.tag;
                  }
              }
          }
          return(T);
      }
      
      block_4:late() {
          for (individual in sim.subpopulations.individuals) {
              for (haplosome in individual.haplosomes) {
                  tes = haplosome.mutationsOfType(m2);
                  teCount = tes.size();
                  jumpCount = teCount %?% rpois(1, teCount * teJumpP) %else% 0;
                  if (jumpCount) {
                      jumpTEs = sample(tes, jumpCount);
                      for (te in jumpTEs) {
                          pos = rdunif(1, 0, L - 1);
                          jumpTE = haplosome.addNewDrawnMutation(m2, pos);
                          jumpTE.tag = sim.tag;
                          sim.tag = sim.tag + 1;
                      }
                  }
              }
          }
      }
      
      block_5:5000 late() {
          all_tes = sortBy(sim.mutationsOfType(m2), "position");
          all_disabledTEs = sortBy(sim.mutationsOfType(m3), "position");
          haplosomeCount = size(sim.subpopulations.haplosomes);
          catn("Active TEs:");
          for (te in all_tes) {
              cat("   TE at " + te.position + ": ");
              active = sim.mutationCounts(NULL, te);
              disabledTE = all_disabledTEs[all_disabledTEs.tag == te.tag];
              if (size(disabledTE) == 0) {
                  disabled = 0;
              } else {
                  disabled = sim.mutationCounts(NULL, disabledTE);
                  all_disabledTEs = all_disabledTEs[all_disabledTEs != disabledTE];
              }
              total = active + disabled;
              cat("frequency " + format("%%0.3f", total/haplosomeCount) + ", ");
              catn(round(active/total * 100) + "%% active");
          }
          catn("\nCompletely disabled TEs: ");
          for (te in all_disabledTEs) {
              freq = sim.mutationFrequencies(NULL, te);
              cat("   TE at " + te.position + ": ");
              catn("frequency " + format("%%0.3f", freq));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeGenomicElement(g1, 9900000, 9999999);
          initializeRecombinationRate(1.5e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:200000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeGenomicElement(g1, 100000, 199999);
          rates = c(1.5e-07, 0.473642, 1.5e-07);
          ends = c(99999, 100000, 199999);
          initializeRecombinationRate(rates, ends);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:200000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.color = "yellow";
          m1.colorSubstitution = "yellow";
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.color = "red";
          m2.colorSubstitution = "red";
          initializeMutationType("m3", 0.5, "f", 0.0);
          m3.color = "blue";
          m3.colorSubstitution = "blue";
          initializeMutationType("m4", 0.5, "f", 0.1);
          m4.color = "green";
          m4.colorSubstitution = "green";
          initializeGenomicElementType("g1", c(m1, m2), c(1, 1e-04));
          initializeGenomicElement(g1, 0, 9999999);
          initializeRecombinationRate(1e-07);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
          sim.addSubpop("p2", 1000);
      }
      
      block_3:mutation(m1, p2) {
          mut.setMutationType(m3);
          return(T);
      }
      
      block_4:mutation(m2, p2) {
          mut.setMutationType(m4);
          return(T);
      }
      
      block_5:10000 early() {
          sim.chromosome.setMutationRate(0.0);
          p1.setMigrationRates(p2, 0.01);
          p2.setMigrationRates(p1, 0.01);
      }
      
      block_6:15000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeMutationRate(5e-08);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 1000000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 100);
          sim.addSubpop("p2", 100);
          sim.addSubpop("p3", 100);
          p1.setMigrationRates(p2, 0.1);
          p2.setMigrationRates(p1, 0.001);
          p1.setMigrationRates(p3, 0.001);
          p3.setMigrationRates(p1, 0.1);
          for (subpop in c(p1, p2, p3)) {
              subpop.setValue("FROH_hist", float(0));
              subpop.setValue("FROH_hist_tick", integer(0));
          }
      }
      
      block_3:500 early() {
          p2.setSubpopulationSize(20);
      }
      
      block_4:700 early() {
          p2.setSubpopulationSize(100);
      }
      
      block_5:1400 early() {
          p3.setSubpopulationSize(20);
      }
      
      block_6:1600 early() {
          p3.setSubpopulationSize(500);
      }
      
      block_7:100:2000 late() {
          if (exists("slimgui") & (community.tick%%10 == 0)) {
              plot = slimgui.createPlot("Froh history", xrange = c(1, community.estimatedLastTick()), yrange = c(0.0, 0.5), xlab = "Tick", ylab = "Mean Froh", width = 500, height = 300);
              plot.addLegend("topRight");
              for (subpop in slimr_zip(c(p1, p2, p3), color = c("red", "cornflowerblue", "chartreuse3"))) {
                  mean_FROH = calcMeanFroh(subpop.individuals);
                  FROH_hist = c(subpop.getValue("FROH_hist"), mean_FROH);
                  FROH_hist_tick = c(subpop.getValue("FROH_hist_tick"), community.tick);
                  subpop.setValue("FROH_hist", FROH_hist);
                  subpop.setValue("FROH_hist_tick", FROH_hist_tick);
                  plot.lines(x = FROH_hist_tick, y = FROH_hist, color = color, lwd = 2.0);
                  plot.legendLineEntry("p" + subpop.id, color, lwd = 2.0);
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          setSeed(1678754586412584448);
          defineConstant("L", 10000000);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.1) %.% color = "red";
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:5000 late() {
          mut1 = sample(p1.haplosomes, 1) %.% addNewDrawnMutation(m2, asInteger(L/2));
          defineGlobal("MUT1", mut1);
      }
      
      block_4:5000:10000 late() {
          allMutsMAF = sim.mutations[sim.mutationFrequencies(p1) >= 0.1];
          muts = sortBy(allMutsMAF, "position");
          if (size(muts) == 0) return;
          if (!MUT1.isSegregating) {
              catn("The focal mutation fixed or was lost.");
              sim.simulationFinished();
              return;
          }
          ld = calcLD_D(MUT1, muts) * 10;
          r = calcLD_Rsquared(MUT1, muts, squared = F);
          r2 = calcLD_Rsquared(MUT1, muts);
          p = muts.position;
          plot = slimgui.createPlot("LD versus R2", xrange = c(0, L - 1), yrange = c(-1, 1), xlab = "tick", ylab = "metric", width = 800, height = 300);
          plot.abline(v = MUT1.position, color = "red", lwd = 2);
          plot.points(p, ld, symbol = 16, color = "cornflowerblue", size = 0.5, alpha = 0.1);
          plot.points(p, r, symbol = 16, color = "chartreuse3", size = 0.5, alpha = 0.1);
          plot.points(p, r2, symbol = 16, color = "black", size = 0.5, alpha = 0.1);
          f = rep(1/201, 201);
          plot.lines(p, filter(ld, f, outside = T), color = "cornflowerblue", lwd = 2);
          plot.lines(p, filter(r, f, outside = T), color = "chartreuse3", lwd = 2);
          plot.lines(p, filter(r2, f, outside = T), color = "black", lwd = 2);
          plot.addLegend("topRight");
          plot.legendPointEntry("R2", symbol = 16, color = "black", size = 0.5);
          plot.legendPointEntry("R", symbol = 16, color = "chartreuse3", size = 0.5);
          plot.legendPointEntry("LD*10", symbol = 16, color = "cornflowerblue", size = 0.5);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:late() {
          inds = p1.individuals;
          catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")");
      }
      
      block_6:2000 late() {
          sim.outputFull(ages = T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 30);
          defineConstant("L", c(0.7, 0.0, 0.0, 0.0, 0.25, 0.5, 0.75, 1.0));
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          if (individual.age > 2) {
              mate = subpop.sampleIndividuals(1, minAge = 3);
              subpop.addCrossed(individual, mate);
          }
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
          p1.individuals.age = rdunif(10, min = 0, max = 7);
      }
      
      block_4:early() {
          inds = p1.individuals;
          ages = inds.age;
          mortality = L[ages];
          survival = 1 - mortality;
          inds.fitnessScaling = survival;
          p1.fitnessScaling = K/(p1.individualCount * mean(survival));
      }
      
      block_5:late() {
          catn(sim.cycle + ": " + paste(sort(p1.individuals.age)));
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          for (s in sim.subpopulations) {
              for (ind in s.individuals) {
                  s.addCrossed(ind, s.sampleIndividuals(1));
              }
          }
          self.active = 0;
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:late() {
          inds = p1.individuals;
          catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")");
      }
      
      block_6:2000 late() {
          sim.outputFull(ages = T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          parents = sample(p1.individuals, p1.individualCount);
          for (i in seq(0, p1.individualCount - 2, by = 2)) {
              parent1 = parents[i];
              parent2 = parents[i + 1];
              p1.addCrossed(parent1, parent2, count = rpois(1, 2.7));
          }
          self.active = 0;
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:late() {
          inds = p1.individuals;
          catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")");
      }
      
      block_6:2000 late() {
          sim.outputFull(ages = T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeMutationType("m2", 1.0, "f", 0.5);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          for (i in 1:5) subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_4:100 early() {
          mutant = sample(p1.individuals.haplosomes, 10);
          mutant.addNewDrawnMutation(m2, 10000);
      }
      
      block_5:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_6:late() {
          inds = p1.individuals;
          catn(sim.cycle + ": " + size(inds) + " (" + max(inds.age) + ")");
      }
      
      block_7:2000 late() {
          sim.outputFull(ages = T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 50);
          defineConstant("N", 10);
          defineConstant("m", 0.01);
          defineConstant("e", 0.1);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          for (i in 1:N) sim.addSubpop(i, (i == 1) %?% 10 %else% 0);
      }
      
      block_4:early() {
          nIndividuals = sum(sim.subpopulations.individualCount);
          nMigrants = rpois(1, nIndividuals * m);
          migrants = sample(sim.subpopulations.individuals, nMigrants);
          for (migrant in migrants) {
              do
              {
                  dest = sample(sim.subpopulations, 1);
              }
              while (dest == migrant.subpopulation) slimr_special__;
              dest.takeMigrants(migrant);
          }
          for (subpop in sim.subpopulations) {
              if (runif(1) < e) sim.killIndividuals(subpop.individuals) else subpop.fitnessScaling = K/subpop.individualCount;
          }
      }
      
      block_5:late() {
          if (sum(sim.subpopulations.individualCount) == 0) stop("Global extinction in cycle " + sim.cycle + ".");
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeMutationType("m2", 0.5, "e", 0.1);
          m2.color = "red";
          initializeMutationType("m3", 0.5, "e", 0.1);
          m3.color = "green";
          initializeGenomicElementType("g1", c(m1, m2, m3), c(0.98, 0.01, 0.01));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          dest = sample(sim.subpopulations, 1);
          dest.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
          sim.addSubpop("p2", 10);
      }
      
      block_4:early() {
          inds = sim.subpopulations.individuals;
          inds_m2 = inds.countOfMutationsOfType(m2);
          inds_m3 = inds.countOfMutationsOfType(m3);
          pref_p1 = 0.5 + (inds_m2 - inds_m3) * 0.1;
          pref_p1 = pmax(pmin(pref_p1, 1.0), 0.0);
          inertia = ifelse(inds.subpopulation.id == 1, 1.0, 0.0);
          pref_p1 = pref_p1 * 0.75 + inertia * 0.25;
          choice = ifelse(runif(inds.size()) < pref_p1, 1, 2);
          moving = inds[choice != inds.subpopulation.id];
          from_p1 = moving[moving.subpopulation == p1];
          from_p2 = moving[moving.subpopulation == p2];
          p2.takeMigrants(from_p1);
          p1.takeMigrants(from_p2);
      }
      
      block_5:early() {
          p1.fitnessScaling = K/p1.individualCount;
          p2.fitnessScaling = K/p2.individualCount;
      }
      
      block_6:mutationEffect(m2, p2) {
          return(1/effect);
      }
      
      block_7:mutationEffect(m3, p1) {
          return(1/effect);
      }
      
      block_8:1000 late() {
          for (id in 1:2) {
              subpop = sim.subpopulations[sim.subpopulations.id == id];
              s = subpop.individualCount;
              inds = subpop.individuals;
              c2 = sum(inds.countOfMutationsOfType(m2));
              c3 = sum(inds.countOfMutationsOfType(m3));
              catn("subpop " + id + " (" + s + "): " + c2 + " m2, " + c3 + " m3");
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          defineConstant("opt1", 0.0);
          defineConstant("opt2", 10.0);
          defineConstant("Tdelta", 10000);
          initializeTrait("rescue", "additive");
          initializeMutationType("m1", NAN, "n", 0.0, 1.0) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_4:early() {
          sim.demandPhenotype(NULL, NULL);
          inds = sim.subpopulations.individuals;
          phenotypes = inds.rescue;
          optimum = (sim.cycle < Tdelta) %?% opt1 %else% opt2;
          deviations = optimum - phenotypes;
          fitnessFunctionMax = dnorm(0.0, 0.0, 5.0);
          adaptation = dnorm(deviations, 0.0, 5.0)/fitnessFunctionMax;
          inds.fitnessScaling = 0.1 + adaptation * 0.9;
          p1.fitnessScaling = min(K/p1.individualCount, 1.5);
      }
      
      block_5:late() {
          if (p1.individualCount == 0) {
              catn("Extinction in cycle " + sim.cycle + ".");
              sim.simulationFinished();
          } else {
              phenotypes = p1.individuals.rescue;
              cat(sim.cycle + ": " + p1.individualCount + " individuals");
              cat(", phenotype mean " + mean(phenotypes));
              if (size(phenotypes) > 1) cat(" (sd " + sd(phenotypes) + ")");
              catn();
          }
      }
      
      block_6:20000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSex();
          defineConstant("K", 500);
          initializeTrait("fecundity", "additive");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 0.3);
          c(m1, m2) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction(NULL, "F") {
          mate = subpop.sampleIndividuals(1, sex = "M");
          if (mate.size()) {
              fecundity = individual.fecundity;
              expectedLitterSize = max(0.0, fecundity + 3);
              litterSize = rpois(1, expectedLitterSize);
              penalty = 3.0/litterSize;
              for (i in seqLen(litterSize)) {
                  offspring = subpop.addCrossed(individual, mate);
                  offspring.setValue("penalty", rgamma(1, penalty, 20));
              }
          }
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 500);
          p1.individuals.setValue("penalty", 1.0);
      }
      
      block_4:early() {
          inds = sim.subpopulations.individuals;
          inds[inds.age > 0] %.% fitnessScaling = 0.0;
          inds = inds[inds.age == 0];
          sim.demandPhenotype(NULL, "fecundity");
          inds.fitnessScaling = inds.getValue("penalty");
          p1.fitnessScaling = K/size(inds);
      }
      
      block_5:late() {
          fecundity = p1.individuals.fecundity;
          expectedSizes = pmax(0.0, fecundity + 3);
          cat(sim.cycle + ": " + p1.individualCount + " individuals");
          cat(", mean litter size " + mean(expectedSizes));
          catn();
      }
      
      block_6:20000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 10);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          deleteFile("mating.txt");
          deleteFile("death.txt");
      }
      
      block_2:reproduction() {
          mate = subpop.sampleIndividuals(1);
          child = subpop.addCrossed(individual, mate);
          child.tag = sim.tag;
          sim.tag = sim.tag + 1;
          line = paste(community.tick, individual.tag, mate.tag, child.tag);
          writeFile("mating.txt", line, append = T);
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
          p1.individuals.tag = 1:10;
          sim.tag = 11;
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:survival() {
          if (!surviving) {
              line = community.tick + " " + individual.tag;
              writeFile("death.txt", line, append = T);
          }
          return(NULL);
      }
      
      block_6:100 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[10]>
      block_init_01:initialize() {
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_02:reproduction() {
          subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_03:1 early() {
          sim.addSubpop("p1", 10) %.% setValue("K", 500);
          sim.addSubpop("p2", 10) %.% setValue("K", 600);
      }
      
      block_04:early() {
          for (subpop in sim.subpopulations) {
              K = subpop.getValue("K");
              subpop.fitnessScaling = K/subpop.individualCount;
          }
      }
      
      block_05:5000 late() {
          ;
      }
      
      block_06:999 late() {
          sim.addSubpop("p3", 0) %.% setValue("K", 750);
      }
      
      block_07:1000 reproduction() {
          founderCount = rdunif(1, 10, 20);
          p1_inds = p1.individuals;
          p2_inds = p2.individuals;
          all_inds = c(p1_inds, p2_inds);
          for (i in seqLen(founderCount)) {
              parent1 = sample(all_inds, 1);
              if (rdunif(1) < 0.2) parent2 = sample(p1_inds, 1) else parent2 = sample(p2_inds, 1);
              p3.addCrossed(parent1, parent2);
          }
          self.active = 0;
      }
      
      block_08:1000 early() {
          c(p1, p2) %.% fitnessScaling = 0.0;
      }
      
      block_09:1999 late() {
          sim.addSubpop("p4", 0) %.% setValue("K", 100);
      }
      
      block_10:2000 reproduction() {
          founderCount = rdunif(1, 10, 20);
          all_inds = p3.individuals;
          for (i in seqLen(founderCount)) {
              parent1 = sample(all_inds, 1);
              parent2 = sample(all_inds, 1);
              p4.addCrossed(parent1, parent2);
          }
          self.active = 0;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeMutationType("m2", 0.0, "f", -0.5);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.05));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          K = sim.getValue("K");
          parents1 = p1.sampleIndividuals(K, replace = T);
          parents2 = p1.sampleIndividuals(K, replace = T);
          for (i in seqLen(K)) p1.addCrossed(parents1[i], parents2[i]);
          self.active = 0;
      }
      
      block_3:1 early() {
          sim.setValue("K", 500);
          sim.addSubpop("p1", sim.getValue("K"));
      }
      
      block_4:early() {
          inds = sim.subpopulations.individuals;
          inds[inds.age > 0] %.% fitnessScaling = 0.0;
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.0, "f", -0.5);
          c(m1, m2) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 0.05));
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          K = sim.getValue("K");
          inds = p1.individuals;
          fitness = p1.cachedFitness(NULL);
          parents1 = sample(inds, K, replace = T, weights = fitness);
          parents2 = sample(inds, K, replace = T, weights = fitness);
          for (i in seqLen(K)) p1.addCrossed(parents1[i], parents2[i]);
          self.active = 0;
      }
      
      block_3:1 early() {
          sim.setValue("K", 500);
          sim.addSubpop("p1", sim.getValue("K"));
      }
      
      block_4:survival() {
          return((individual.age == 0));
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          defineConstant("K", 1000);
          defineConstant("N", 10);
          defineConstant("M", 0.01);
          defineConstant("R", 1.04);
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          litterSize = rpois(1, R);
          for (i in seqLen(litterSize)) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              if (mate.size()) subpop.addCrossed(individual, mate);
          }
      }
      
      block_3:1 early() {
          for (i in seqLen(N)) sim.addSubpop(i, (i == 0) %?% 100 %else% 0);
      }
      
      block_4:1 late() {
          log = community.createLogFile("sim_log.txt", sep = "\t", logInterval = 10);
          log.addCycle();
          log.addPopulationSize();
          log.addMeanSDColumns("size", "sim.subpopulations.individualCount;");
          log.addCustomColumn("pop_migrants", "sum(sim.subpopulations.individuals.migrant);");
          log.addMeanSDColumns("migrants", "sapply(sim.subpopulations, 'sum(applyValue.individuals.migrant);');");
      }
      
      block_5:early() {
          inds = sim.subpopulations.individuals;
          ages = inds.age;
          inds[ages > 0] %.% fitnessScaling = 0.0;
          inds = inds[ages == 0];
          numMigrants = rbinom(1, inds.size(), M);
          if (numMigrants) {
              migrants = sample(inds, numMigrants);
              currentSubpopID = migrants.subpopulation.id;
              displacement = -1 + rbinom(migrants.size(), 1, 0.5) * 2;
              newSubpopID = currentSubpopID + displacement;
              actuallyMoving = (newSubpopID >= 0) & (newSubpopID < N);
              if (sum(actuallyMoving)) {
                  migrants = migrants[actuallyMoving];
                  newSubpopID = newSubpopID[actuallyMoving];
                  for (subpop in sim.subpopulations) subpop.takeMigrants(migrants[newSubpopID == subpop.id]);
              }
          }
          for (subpop in sim.subpopulations) {
              juvenileCount = sum(subpop.individuals.age == 0);
              subpop.fitnessScaling = K/juvenileCount;
          }
      }
      
      block_6:1001 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("K", 1000);
          defineConstant("N", 10);
          defineConstant("M", 0.01);
          defineConstant("R", 1.04);
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          litterSize = rpois(1, R);
          for (i in seqLen(litterSize)) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              if (mate.size()) subpop.addCrossed(individual, mate);
          }
      }
      
      block_3:1 early() {
          for (i in seqLen(N)) sim.addSubpop(i, (i == 0) %?% 100 %else% 0);
      }
      
      block_4:1 late() {
          log = community.createLogFile("sim_log.txt", sep = "\t", logInterval = 10);
          log.addCycle();
          log.addPopulationSize();
          log.addMeanSDColumns("size", "sim.subpopulations.individualCount;");
          log.addCustomColumn("pop_migrants", "sum(sim.subpopulations.individuals.migrant);");
          log.addMeanSDColumns("migrants", "sapply(sim.subpopulations, 'sum(applyValue.individuals.migrant);');");
      }
      
      block_5:early() {
          inds = sim.subpopulations.individuals;
          sim.killIndividuals(inds[inds.age > 0]);
          for (subpop in sim.subpopulations) subpop.fitnessScaling = K/subpop.individualCount;
      }
      
      block_6:survival() {
          if (!surviving) return(NULL);
          if (runif(1) >= M) return(NULL);
          subpops = sim.subpopulations;
          newSubpopID = subpop.id + (-1 + rbinom(1, 1, 0.5) * 2);
          newSubpop = subpops[subpops.id == newSubpopID];
          if (newSubpop.size()) return(newSubpop);
          return(NULL);
      }
      
      block_7:1001 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("K", 50000);
          defineConstant("R", 1.1);
          defineConstant("M", K/(R - 1));
          initializeSLiMModelType("nonWF");
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 50);
          sim.addSubpop("p2", 50);
          sim.addSubpop("p3", 50);
          log = community.createLogFile("sim_log.txt", logInterval = 1);
          log.addCycle();
          log.addSubpopulationSize(p1);
          log.addSubpopulationSize(p2);
          log.addSubpopulationSize(p3);
      }
      
      block_3:reproduction(p1) {
          litterSize = rpois(1, R);
          for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_4:reproduction(p2) {
          n_t = subpop.individualCount;
          n_t_plus_1 = (R * n_t)/(1 + n_t/M);
          mean_litter_size = n_t_plus_1/n_t;
          litterSize = rpois(1, mean_litter_size);
          for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_5:reproduction(p3) {
          litterSize = rpois(1, R);
          for (i in seqLen(litterSize)) subpop.addCrossed(individual, subpop.sampleIndividuals(1));
      }
      
      block_6:early() {
          inds = p1.individuals;
          inds[inds.age > 0] %.% fitnessScaling = 0.0;
          n_t_plus_pt5 = sum(inds.age == 0);
          p1.fitnessScaling = K/n_t_plus_pt5;
          inds = p2.individuals;
          inds[inds.age > 0] %.% fitnessScaling = 0.0;
          inds = p3.individuals;
          inds[inds.age > 0] %.% fitnessScaling = 0.0;
          n_t_plus_pt5 = sum(inds.age == 0);
          p3.fitnessScaling = 1/(1 + (n_t_plus_pt5/R)/M);
      }
      
      block_7:200 late() {
          log = community.logFiles;
          log.logRow();
          log.setLogInterval(NULL);
          if (exists("slimgui")) {
              cycle_data = slimgui.logFileData(log, "cycle");
              p1_data = slimgui.logFileData(log, "p1_num_individuals");
              p2_data = slimgui.logFileData(log, "p2_num_individuals");
              p3_data = slimgui.logFileData(log, "p3_num_individuals");
              plot = slimgui.createPlot("Population Growth", xlab = "Generation", ylab = "Population size", width = 500, height = 250);
              plot.abline(h = 50000, color = "#999999", lwd = 1.0);
              plot.lines(cycle_data, p1_data, "cornflowerblue", lwd = 2);
              plot.lines(cycle_data, p2_data, "red", lwd = 2);
              plot.lines(cycle_data, p3_data, "chartreuse3", lwd = 2);
              plot.addLegend("topLeft", inset = 0, labelSize = 13);
              plot.legendLineEntry("p1", "cornflowerblue", lwd = 2);
              plot.legendLineEntry("p2", "red", lwd = 2);
              plot.legendLineEntry("p3", "chartreuse3", lwd = 2);
              plot.write("Population Growth.pdf");
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          defineConstant("K", 450);
          defineConstant("FECUN", 0.2);
          defineConstant("OPT", 0.0);
          defineConstant("SIGMA_C", 0.5);
          defineConstant("SIGMA_S", 1.0);
          defineConstant("SIGMA_M", 0.1);
          defineConstant("NORM_C", dnorm(0.0, mean = 0, sd = SIGMA_C));
          defineConstant("NORM_S", dnorm(0.0, mean = 0, sd = SIGMA_S));
          defineConstant("MAXGEN", 4000);
          initializeSLiMModelType("nonWF");
          initializeTrait("quant", "a");
          initializeMutationType("m2", NAN, "n", 0.0, 0.01);
          m2.convertToSubstitution = T;
          initializeGenomicElementType("g1", m2, 1.0);
          initializeGenomicElement(g1, 0, 1000000000 - 1);
          initializeMutationRate(1e-10);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:first() {
          sim.demandPhenotype(NULL, "quant");
      }
      
      block_3:reproduction() {
          inds = p1.individuals;
          litterSizes = rpois(size(inds), FECUN);
          first_parents = inds[litterSizes > 0];
          litterSizes = litterSizes[litterSizes > 0];
          for (first_parent in slimr_zip(first_parents, litterSize = litterSizes)) {
              candidates = p1.subsetIndividuals(exclude = first_parent);
              weights = dnorm(candidates.quant, first_parent.quant, SIGMA_M);
              mate = sample(candidates, 1, weights = weights);
              p1.addCrossed(first_parent, mate, count = litterSize);
          }
          self.active = 0;
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", K);
          defineConstant("LOG", community.createLogFile("log.csv"));
          LOG.addTick();
          LOG.addPopulationSize();
          LOG.addMeanSDColumns("quant", "p1.individuals.quant;");
          plot = slimgui.createPlot("phenotype distribution ~ tick", xrange = c(1, MAXGEN), yrange = c(-1.5, 1.5), xlab = "tick", ylab = "phenotype", width = 600, height = 150);
      }
      
      block_5:1: early() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenos = inds.quant;
          c = sapply(inds, "sum(dnorm(phenos, applyValue.quant, SIGMA_C)) / NORM_C;");
          competition_F = K/c;
          stab_sel_F = dnorm(phenos, OPT, SIGMA_S)/NORM_S;
          inds.fitnessScaling = pmax(0.0, competition_F * stab_sel_F);
      }
      
      block_6:1:MAXGEN late() {
          if (p1.individualCount == 0) community.simulationFinished();
          if (community.tick%%5 != 0) return;
          sim.demandPhenotype(NULL, "quant");
          LOG.logRow();
          if (exists("slimgui")) {
              tick = slimgui.logFileData(LOG, "tick");
              n = slimgui.logFileData(LOG, "num_individuals");
              mean = slimgui.logFileData(LOG, "quant_mean");
              sd = slimgui.logFileData(LOG, "quant_sd");
              plot = slimgui.createPlot("phenotype ~ tick", xrange = c(1, MAXGEN), yrange = c(-1.5, 1.5), xlab = "tick", ylab = "phenotype", width = 600, height = 150);
              plot.lines(x = tick, y = mean, color = "red", lwd = 2.0);
              plot.lines(x = tick, y = mean + sd * 2, color = "lightpink", lwd = 1.0);
              plot.lines(x = tick, y = mean - sd * 2, color = "lightpink", lwd = 1.0);
              plot = slimgui.createPlot("N ~ tick", xrange = c(1, MAXGEN), yrange = c(400, 1000), xlab = "tick", ylab = "N", width = 600, height = 150);
              plot.lines(x = tick, y = n, color = "red", lwd = 2.0);
              if (community.tick%%20 == 0) {
                  plot = slimgui.plotWithTitle("phenotype distribution ~ tick");
                  plot.points(x = rep(community.tick, p1.individualCount), y = p1.individuals.quant, size = 0.1, alpha = 0.1);
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 200);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          fertilizedOvules = rbinom(1, 30, 0.5);
          other = (subpop == p1) %?% p2 %else% p1;
          pollenSources = ifelse(runif(fertilizedOvules) < 0.99, subpop, other);
          for (source in pollenSources) subpop.addCrossed(individual, source.sampleIndividuals(1));
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 10);
          sim.addSubpop("p2", 10);
      }
      
      block_4:early() {
          for (subpop in sim.subpopulations) subpop.fitnessScaling = K/subpop.individualCount;
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_1:function (+)readMatrix(s$ path, [string$ sep = ","]) {
          if (!fileExists(path)) stop("readMatrix(): File not found at path " + path);
          df = readCSV(path, colNames = F, sep = sep);
          m = df.asMatrix();
          return(m);
      }
      
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 10);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          defineConstant("M", readMatrix("mating.txt", sep = ""));
          defineConstant("D", readMatrix("death.txt", sep = ""));
          defineConstant("Mt", drop(M[, 0]));
          defineConstant("Dt", drop(D[, 0]));
      }
      
      block_3:reproduction() {
          m = M[Mt == community.tick, ];
          for (index in seqLen(nrow(m))) {
              row = m[index, ];
              ind = subpop.subsetIndividuals(tag = row[, 1]);
              mate = subpop.subsetIndividuals(tag = row[, 2]);
              child = subpop.addCrossed(ind, mate);
              child.tag = row[, 3];
          }
          self.active = 0;
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", 10);
          p1.individuals.tag = 1:10;
      }
      
      block_5:early() {
          inds = p1.individuals;
          inds.fitnessScaling = 1.0;
          d = drop(D[Dt == community.tick, 1]);
          indices = match(d, inds.tag);
          inds[indices] %.% fitnessScaling = 0.0;
      }
      
      block_6:100 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 100000);
          defineConstant("L", 100000);
          defineConstant("H", 0.001);
          initializeMutationType("m1", 1.0, "f", 0.0);
          initializeMutationType("m2", 1.0, "f", 0.1);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeChromosome(1, L, type = "H");
          initializeGenomicElement(g1);
          initializeMutationRate(0);
          initializeRecombinationRate(0);
      }
      
      block_2:reproduction() {
          if (runif(1) < H) {
              HGTsource = p1.sampleIndividuals(1, exclude = individual) %.% haplosomes;
              do
              {
                  breaks = rdunif(2, max = L - 1);
              }
              while (breaks[0] == breaks[1]) slimr_special__;
              if (breaks[0] > breaks[1]) breaks = c(0, breaks[1], breaks[0]);
              subpop.addRecombinant(individual.haplosomes, HGTsource, breaks, NULL, NULL, NULL, randomizeStrands = F);
          } else {
              subpop.addCloned(individual);
          }
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 2);
          h = p1.individuals.haplosomes;
          h[0] %.% addNewDrawnMutation(m2, asInteger(L * 0.25));
          h[1] %.% addNewDrawnMutation(m2, asInteger(L * 0.75));
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:late() {
          muts = sim.mutations;
          freqs = sim.mutationFrequencies(NULL, muts);
          if (all(freqs == 1.0)) {
              catn(sim.cycle + ": " + sum(freqs == 1.0) + " fixed.");
              sim.simulationFinished();
          }
      }
      
      block_6:1000000 late() {
          catn(sim.cycle + ": no result.");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          defineConstant("K", 500);
          defineConstant("MU", 1e-07);
          defineConstant("R", 1e-07);
          defineConstant("L1", 100000 - 1);
          initializeSLiMModelType("nonWF");
          initializeSex();
          initializeMutationRate(MU);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L1);
          initializeRecombinationRate(R);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", K);
          sim.addSubpop("p2", 0);
      }
      
      block_3:reproduction(p1) {
          g_1 = individual.haploidGenome1;
          g_2 = individual.haploidGenome2;
          for (meiosisCount in 1:5) {
              if (individual.sex == "M") {
                  breaks = sim.chromosomes.drawBreakpoints(individual);
                  s_1 = p2.addRecombinant(g_1, g_2, breaks, NULL, NULL, NULL, "M", randomizeStrands = F);
                  s_2 = p2.addRecombinant(g_2, g_1, breaks, NULL, NULL, NULL, "M", randomizeStrands = F);
                  breaks = sim.chromosomes.drawBreakpoints(individual);
                  s_3 = p2.addRecombinant(g_1, g_2, breaks, NULL, NULL, NULL, "M", randomizeStrands = F);
                  s_4 = p2.addRecombinant(g_2, g_1, breaks, NULL, NULL, NULL, "M", randomizeStrands = F);
              } else if (individual.sex == "F") {
                  e = p2.addRecombinant(g_1, g_2, NULL, NULL, NULL, NULL, "F", randomizeStrands = T);
              }
          }
      }
      
      block_4:reproduction(p2, "F") {
          mate = p2.sampleIndividuals(1, sex = "M", tagL0 = F);
          mate.tagL0 = T;
          child = p1.addRecombinant(individual.haploidGenome1, NULL, NULL, mate.haploidGenome1, NULL, NULL);
      }
      
      block_5:early() {
          if (sim.cycle%%2 == 0) {
              p1.fitnessScaling = 0.0;
              p2.individuals.tagL0 = F;
              sim.chromosomes.setMutationRate(0.0);
          } else {
              p2.fitnessScaling = 0.0;
              p1.fitnessScaling = K/p1.individualCount;
              sim.chromosomes.setMutationRate(MU);
          }
      }
      
      block_6:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_1:function (i)driveBreakpoints(o<Haplosome>$ gen1, o<Haplosome>$ gen2) {
          breaks = sim.chromosomes.drawBreakpoints();
          gen1has = gen1.containsMarkerMutation(m2, D_pos);
          gen2has = gen2.containsMarkerMutation(m2, D_pos);
          if (gen1has == gen2has) return(breaks);
          polarity = sum(breaks <= D_pos)%%2;
          polarityI = (gen1has %?% 0 %else% 1);
          desiredPolarity = (runif(1) < D_prob) %?% polarityI %else% !polarityI;
          if (desiredPolarity != polarity) return(c(0, breaks));
          return(breaks);
      }
      
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          defineConstant("D_pos", 20000);
          defineConstant("D_prob", 0.8);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeMutationType("m2", 0.1, "f", -0.1);
          m2.color = "red";
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_3:reproduction() {
          m = subpop.sampleIndividuals(1);
          b1 = driveBreakpoints(individual.haploidGenome1, individual.haploidGenome2);
          b2 = driveBreakpoints(m.haploidGenome1, m.haploidGenome2);
          subpop.addRecombinant(individual.haploidGenome1, individual.haploidGenome2, b1, m.haploidGenome1, m.haploidGenome2, b2, randomizeStrands = F);
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_5:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_6:100 early() {
          target = sample(p1.haplosomes, 10);
          target.addNewDrawnMutation(m2, D_pos);
      }
      
      block_7:100:1000 late() {
          mut = sim.mutationsOfType(m2);
          if (size(mut) == 0) {
              catn(sim.cycle + ": LOST");
              sim.simulationFinished();
          } else if (sim.mutationFrequencies(NULL, mut) == 1.0) {
              catn(sim.cycle + ": FIXED");
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(keepPedigrees = T);
          initializeSex();
          defineConstant("K", 500);
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction(p1) {
          matureFemales = subpop.subsetIndividuals(sex = "F", minAge = 7);
          for (female in matureFemales) {
              if (female.tag < 0) {
                  mate = subpop.sampleIndividuals(1, sex = "M", minAge = 7);
              } else {
                  mate = sim.individualsWithPedigreeIDs(female.tag);
              }
              if (mate.size()) {
                  female.tag = mate.pedigreeID;
                  subpop.addCrossed(female, mate, count = rpois(1, 5));
              } else {
                  catn(sim.cycle + ": No mate found for tag " + female.tag);
              }
          }
          self.active = 0;
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", 100);
          p1inds = p1.individuals;
          p1inds.age = rdunif(size(p1.individuals), min = 0, max = 10);
          p1inds.tag = -1;
          sim.addSubpop("p1000", 0);
      }
      
      block_4:early() {
          offspringFemales = p1.subsetIndividuals(sex = "F", maxAge = 0);
          offspringFemales.tag = -1;
          p1.fitnessScaling = K/p1.individualCount;
          p1000.individuals.tag = 0;
          maleRefs = p1.subsetIndividuals(sex = "F") %.% tag;
          maleRefs = maleRefs[maleRefs != -1];
          referencedDeadMales = sim.individualsWithPedigreeIDs(maleRefs, p1000);
          referencedDeadMales.tag = 1;
      }
      
      block_5:survival(p1) {
          if (!surviving) if (individual.sex == "M") return(p1000);
          return(NULL);
      }
      
      block_6:survival(p1000) {
          return((individual.tag == 1));
      }
      
      block_7:late() {
          catn(sim.cycle + ": p1 (" + p1.individualCount + ")" + ", p1000 (" + p1000.individualCount + ")");
      }
      
      block_8:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K", 500);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction() {
          if (individual.tagL0 == F) {
              if (runif(1) < 0.7) {
                  mate = subpop.sampleIndividuals(1, tagL0 = T);
                  offspring = subpop.addCrossed(individual, mate);
                  offspring.tagL0 = (runif(1) <= 0.5);
              } else {
                  offspring = subpop.addSelfed(individual);
                  offspring.tagL0 = F;
              }
          }
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", K);
          p1.individuals.tagL0 = (runif(p1.individualCount) <= 0.5);
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:1:2000 late() {
          ratio = mean(p1.individuals.tagL0);
          catn(sim.cycle + ": " + ratio);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("K", 2000);
          defineConstant("P_OFFSPRING_MALE", 0.8);
          initializeSLiMModelType("nonWF");
          initializeMutationRate(1e-08);
          initializeMutationType("m1", 0.0, "f", 0.0);
          m1.convertToSubstitution = T;
          m1.setDefaultHemizygousDominanceForTrait(NULL, 1.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 999999);
          initializeRecombinationRate(1e-06);
          initializeSex();
      }
      
      block_2:reproduction(NULL, "F") {
          gen1 = individual.haploidGenome1;
          gen2 = individual.haploidGenome2;
          if (rbinom(1, 1, P_OFFSPRING_MALE)) {
              subpop.addRecombinant(gen1, gen2, NULL, NULL, NULL, NULL, "M", randomizeStrands = T);
          } else {
              mate = subpop.sampleIndividuals(1, sex = "M");
              subpop.addRecombinant(gen1, gen2, NULL, mate.haploidGenome1, NULL, NULL, "F", randomizeStrands = T);
          }
      }
      
      block_3:1 early() {
          mCount = asInteger(K * P_OFFSPRING_MALE);
          fCount = K - mCount;
          sim.addSubpop("p1", mCount, sexRatio = 1.0, haploid = T);
          sim.addSubpop("p2", fCount, sexRatio = 0.0, haploid = F);
          p1.takeMigrants(p2.individuals);
          p2.removeSubpopulation();
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("K", 500);
          initializeSLiMModelType("nonWF");
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          m1.convertToSubstitution = T;
          ids = 1:7;
          symbols = c("A", "X", "Y", "P", "Q", "R", "S");
          lengths = c(3000000, 2000000, 1000000, 1000000, 1000000, 1000000, 1000000);
          types = c("A", "X", "Y", "H", "H", "H", "H");
          for (id in slimr_zip(ids, symbol = symbols, length = lengths, type = types)) {
              initializeChromosome(id, length, type, symbol);
              initializeMutationRate(1e-07);
              initializeRecombinationRate(1e-07);
              initializeGenomicElement(g1);
          }
      }
      
      block_2:reproduction(NULL, "F") {
          mate = subpop.sampleIndividuals(1, sex = "M");
          pattern = Dictionary();
          sim.addPatternForClone("P", pattern, individual);
          sim.addPatternForClone("Q", pattern, runif(1) < 0.5 %?% individual %else% mate);
          sim.addPatternForCross("R", pattern, individual, mate);
          ind_hapS = individual.haplosomesForChromosomes("S");
          mate_hapS = mate.haplosomesForChromosomes("S");
          sim.addPatternForRecombinant("S", pattern, ind_hapS, mate_hapS, NULL, NULL, NULL, NULL);
          subpop.addMultiRecombinant(pattern, parent1 = individual, parent2 = mate, randomizeStrands = F);
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", K);
      }
      
      block_4:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_5:1000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("A1_LEN", 20000000);
          defineConstant("PAR1_LEN", 2771479);
          defineConstant("PAR2_LEN", 329513);
          defineConstant("X_LEN", 156040895 - (PAR1_LEN + PAR2_LEN));
          defineConstant("Y_LEN", 57227415 - (PAR1_LEN + PAR2_LEN));
          defineConstant("MU", 1e-08);
          defineConstant("R", 1e-07);
          defineConstant("N", 500);
          defineConstant("REC", N * 10);
          defineConstant("RUNTIME", N * 50);
          initializeSLiMModelType("nonWF");
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          for (id in slimr_zip(1:5, length = c(A1_LEN, PAR1_LEN, X_LEN, Y_LEN, PAR2_LEN), type = c("A", "A", "X", "Y", "A"), symbol = c("A1", "P1", "X", "Y", "P2"))) {
              chr = initializeChromosome(id, length, type = type, symbol = symbol);
              initializeGenomicElement(g1);
              initializeMutationRate(MU);
              initializeRecombinationRate(R);
              defineConstant(paste0("CHR_", symbol), chr);
          }
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
      }
      
      block_3:REC late() {
          log = community.createLogFile("PAR_Ne.csv", logInterval = 10);
          log.addTick();
          log.addCustomColumn("Ne_A1", "estimateNe_Heterozygosity(p1, CHR_A1);");
          log.addCustomColumn("Ne_P1", "estimateNe_Heterozygosity(p1, CHR_P1);");
          log.addCustomColumn("Ne_X", "estimateNe_Heterozygosity(p1, CHR_X);");
          log.addCustomColumn("Ne_Y", "estimateNe_Heterozygosity(p1, CHR_Y);");
          log.addCustomColumn("Ne_P2", "estimateNe_Heterozygosity(p1, CHR_P2);");
          defineConstant("LOG", log);
      }
      
      block_4:reproduction() {
          for (i in seqLen(N)) {
              parentF = p1.sampleIndividuals(1, sex = "F");
              parentM = p1.sampleIndividuals(1, sex = "M");
              breaks_F_P1 = CHR_P1.drawBreakpoints(parent = parentF);
              breaks_F_X = CHR_X.drawBreakpoints(parent = parentF);
              breaks_F_P2 = CHR_P2.drawBreakpoints(parent = parentF);
              breaks_M_P1 = CHR_P1.drawBreakpoints(parent = parentM);
              breaks_M_P2 = CHR_P2.drawBreakpoints(parent = parentM);
              strands_F_P1 = parentF.haplosomesForChromosomes(CHR_P1);
              strands_F_X = parentF.haplosomesForChromosomes(CHR_X);
              strands_F_P2 = parentF.haplosomesForChromosomes(CHR_P2);
              strands_M_P1 = parentM.haplosomesForChromosomes(CHR_P1);
              strands_M_X = parentM.haplosomesForChromosomes(CHR_X)[0];
              strands_M_Y = parentM.haplosomesForChromosomes(CHR_Y);
              strands_M_P2 = parentM.haplosomesForChromosomes(CHR_P2);
              initial_F_P1 = rbinom(1, 1, 0.5);
              initial_M_P1 = rbinom(1, 1, 0.5);
              s1_F_P1 = strands_F_P1[initial_F_P1];
              s2_F_P1 = strands_F_P1[1 - initial_F_P1];
              s1_M_P1 = strands_M_P1[initial_M_P1];
              s2_M_P1 = strands_M_P1[1 - initial_M_P1];
              pattern = sim.addPatternForRecombinant(CHR_P1, NULL, s1_F_P1, s2_F_P1, breaks_F_P1, s1_M_P1, s2_M_P1, breaks_M_P1, randomizeStrands = F);
              initial_F_X = initial_F_P1;
              if (size(breaks_F_P1)%%2 == 1) initial_F_X = 1 - initial_F_X;
              if (runif(1) < R) initial_F_X = 1 - initial_F_X;
              initial_M_XY = initial_M_P1;
              if (size(breaks_M_P1)%%2 == 1) initial_M_XY = 1 - initial_M_XY;
              if (runif(1) < R) initial_M_XY = 1 - initial_M_XY;
              sex = ((initial_M_XY == 0) %?% "F" %else% "M");
              s1_F_X = strands_F_X[initial_F_X];
              s2_F_X = strands_F_X[1 - initial_F_X];
              if (sex == "F") {
                  sim.addPatternForRecombinant(CHR_X, pattern, s1_F_X, s2_F_X, breaks_F_X, strands_M_X, NULL, NULL, sex = sex, randomizeStrands = F);
                  sim.addPatternForNull(CHR_Y, pattern, sex = sex);
              } else {
                  sim.addPatternForRecombinant(CHR_X, pattern, s1_F_X, s2_F_X, breaks_F_X, NULL, NULL, NULL, sex = sex, randomizeStrands = F);
                  sim.addPatternForClone(CHR_Y, pattern, parent = parentM, sex = sex);
              }
              initial_F_P2 = initial_F_X;
              if (size(breaks_F_X)%%2 == 1) initial_F_P2 = 1 - initial_F_P2;
              if (runif(1) < R) initial_F_P2 = 1 - initial_F_P2;
              initial_M_P2 = initial_M_XY;
              if (runif(1) < R) initial_M_P2 = 1 - initial_M_P2;
              s1_F_P2 = strands_F_P2[initial_F_P2];
              s2_F_P2 = strands_F_P2[1 - initial_F_P2];
              s1_M_P2 = strands_M_P2[initial_M_P2];
              s2_M_P2 = strands_M_P2[1 - initial_M_P2];
              sim.addPatternForRecombinant(CHR_P2, pattern, s1_F_P2, s2_F_P2, breaks_F_P2, s1_M_P2, s2_M_P2, breaks_M_P2, randomizeStrands = F);
              subpop.addMultiRecombinant(pattern, sex = sex, parent1 = parentF, parent2 = parentM, randomizeStrands = F);
          }
          self.active = 0;
      }
      
      block_5:2: early() {
          adults = p1.subsetIndividuals(minAge = 1);
          sim.killIndividuals(adults);
      }
      
      block_6:REC:(RUNTIME + 1) early() {
          if ((community.tick%%10 == 1) & exists("slimgui")) {
              ticks = slimgui.logFileData(LOG, "tick");
              Ne_A1 = slimgui.logFileData(LOG, "Ne_A1");
              Ne_P1 = slimgui.logFileData(LOG, "Ne_P1");
              Ne_X = slimgui.logFileData(LOG, "Ne_X");
              Ne_Y = slimgui.logFileData(LOG, "Ne_Y");
              Ne_P2 = slimgui.logFileData(LOG, "Ne_P2");
              plot = slimgui.createPlot("Ne Estimates", xrange = c(REC, RUNTIME), yrange = c(0, N * 2), xlab = "Tick", ylab = "Population size", width = 1000, height = 400);
              plot.axis(2, at = c(0, N, N * 2));
              plot.abline(h = N, color = "black", lwd = 2.0);
              plot.lines(ticks, Ne_A1, "chartreuse3", lwd = 2.0);
              plot.abline(h = mean(Ne_A1), color = "chartreuse3", lwd = 1.0);
              plot.lines(ticks, Ne_P1, "turquoise3", lwd = 2.0);
              plot.abline(h = mean(Ne_P1), color = "turquoise3", lwd = 1.0);
              plot.lines(ticks, Ne_X, "red", lwd = 2.0);
              plot.abline(h = mean(Ne_X), color = "red", lwd = 1.0);
              plot.lines(ticks, Ne_Y, "orchid2", lwd = 2.0);
              plot.abline(h = mean(Ne_Y), color = "orchid2", lwd = 1.0);
              plot.lines(ticks, Ne_P2, "cornflowerblue", lwd = 2.0);
              plot.abline(h = mean(Ne_P2), color = "cornflowerblue", lwd = 1.0);
              plot.addLegend("topLeft", labelSize = 12);
              plot.legendLineEntry("N", "black", lwd = 2.0);
              plot.legendLineEntry("Ne (A1)", "chartreuse3", lwd = 2.0);
              plot.legendLineEntry("Ne (P1)", "turquoise3", lwd = 2.0);
              plot.legendLineEntry("Ne (X)", "red", lwd = 2.0);
              plot.legendLineEntry("Ne (Y)", "orchid2", lwd = 2.0);
              plot.legendLineEntry("Ne (P2)", "cornflowerblue", lwd = 2.0);
              if (community.tick == RUNTIME + 1) {
                  plot.write("Ne_EST.pdf");
                  sim.simulationFinished();
              }
          }
      }
      
      block_7:function (float)estimateNe_Heterozygosity(o<Subpopulation>$ subpop, [No<Chromosome>$ chromosome = NULL]) {
          if (isNULL(chromosome)) {
              if (size(sim.chromosomes) == 1) chromosome = sim.chromosomes else stop("ERROR: in a multi-chrom model, a chromosome must be supplied.");
          }
          haplosomes = subpop.haplosomesForChromosomes(chromosome, includeNulls = F);
          pi = calcHeterozygosity(haplosomes);
          return(pi/(4 * MU));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          defineConstant("K", 500);
          defineConstant("R_AGE_M", 3);
          defineConstant("R_AGE_F", 4);
          defineConstant("FECUN", 0.2);
          initializeSLiMModelType("nonWF");
          initializeSex();
      }
      
      block_2:1 first() {
          sim.addSubpop("p1", K);
          p1.individuals.age = rdunif(K, min = 0, max = 15);
          p1.individuals.tag = -1;
      }
      
      block_3:first() {
          mated_individuals = p1.individuals;
          mated_individuals = mated_individuals[mated_individuals.tag >= 0];
          if (size(mated_individuals) > 0) {
              tags = mated_individuals.tag;
              tag_counts = tabulate(tags);
              tags_to_fix = which(tag_counts == 1);
              unmated_indices = match(tags_to_fix, tags);
              mated_individuals[unmated_indices] %.% tag = -1;
          }
          next_tag = max(p1.individuals.tag) + 1;
          unmated_F = p1.subsetIndividuals(sex = "F", tag = -1, minAge = R_AGE_F);
          unmated_M = p1.subsetIndividuals(sex = "M", tag = -1, minAge = R_AGE_M);
          pair_count = min(size(unmated_F), size(unmated_M));
          unmated_F = sample(unmated_F, pair_count, replace = F);
          unmated_M = sample(unmated_M, pair_count, replace = F);
          for (f in slimr_zip(unmated_F, m = unmated_M, tag = seqLen(pair_count) + next_tag)) {
              f.tag = tag;
              m.tag = tag;
          }
      }
      
      block_4:reproduction() {
          mated_F = p1.subsetIndividuals(sex = "F");
          mated_F = mated_F[mated_F.tag >= 0];
          mated_M = p1.subsetIndividuals(sex = "M");
          mated_M = mated_M[mated_M.tag >= 0];
          male_indices = match(mated_F.tag, mated_M.tag);
          mated_M = mated_M[male_indices];
          pair_count = size(mated_F);
          for (f in slimr_zip(mated_F, m = mated_M, c = rpois(pair_count, FECUN), new_tag = seqLen(pair_count))) {
              f.tag = new_tag;
              m.tag = new_tag;
              offspring = p1.addCrossed(f, m, count = c);
              offspring.tag = -1;
          }
          self.active = 0;
      }
      
      block_5:early() {
          p1.fitnessScaling = K/p1.individualCount;
      }
      
      block_6:10000 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("MU", 1e-07);
          defineConstant("P_MZTWIN", 0.02);
          defineConstant("K", 500);
          initializeSLiMModelType("nonWF");
          initializeSex();
          initializeMutationType("m1", 0.5, "f", 0.0) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 10000000 - 1);
          initializeMutationRate(MU);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction(NULL, "F") {
          mate = subpop.sampleIndividuals(1, sex = "M");
          if (runif(1) < (1 - P_MZTWIN)) {
              child1 = subpop.addCrossed(individual, mate);
              child2 = subpop.addCrossed(individual, mate);
          } else {
              ind_haplos = sample(individual.haplosomes, 2, replace = F);
              mate_haplos = sample(mate.haplosomes, 2, replace = F);
              breaks1 = sim.chromosome.drawBreakpoints(individual);
              breaks2 = sim.chromosome.drawBreakpoints(mate);
              sex = sample(c("M", "F"), 1);
              twin1 = subpop.addRecombinant(ind_haplos[0], ind_haplos[1], breaks1, mate_haplos[0], mate_haplos[1], breaks2, sex, individual, mate, randomizeStrands = F);
              sim.chromosome.setMutationRate(0.0);
              twin2 = subpop.addRecombinant(ind_haplos[0], ind_haplos[1], breaks1, mate_haplos[0], mate_haplos[1], breaks2, sex, individual, mate, randomizeStrands = F);
              sim.chromosome.setMutationRate(MU);
              tick = community.tick;
              twin1_muts_hap0 = twin1.haplosomes[0] %.% mutations;
              twin1_newmuts_hap0 = twin1_muts_hap0[twin1_muts_hap0.originTick == tick];
              twin2.haplosomes[0] %.% addMutations(twin1_newmuts_hap0);
              twin1_muts_hap1 = twin1.haplosomes[1] %.% mutations;
              twin1_newmuts_hap1 = twin1_muts_hap1[twin1_muts_hap1.originTick == tick];
              twin2.haplosomes[1] %.% addMutations(twin1_newmuts_hap1);
          }
      }
      
      block_3:1 early() {
          sim.addSubpop("p1", K);
      }
      
      block_4:1:2000 early() {
          p1.fitnessScaling = K/p1.individualCount;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.x = runif(p1.individualCount);
          p1.individuals.y = runif(p1.individualCount);
      }
      
      block_3:modifyChild() {
          do
          {
              child.x = parent1.x + rnorm(1, 0, 0.02);
          }
          while ((child.x < 0.0) | (child.x > 1.0)) slimr_special__;
          do
          {
              child.y = parent1.y + rnorm(1, 0, 0.02);
          }
          while ((child.y < 0.0) | (child.y > 1.0)) slimr_special__;
          return(T);
      }
      
      block_4:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.x = runif(p1.individualCount);
          p1.individuals.y = runif(p1.individualCount);
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:modifyChild() {
          do
          {
              child.x = parent1.x + rnorm(1, 0, 0.02);
          }
          while ((child.x < 0.0) | (child.x > 1.0)) slimr_special__;
          do
          {
              child.y = parent1.y + rnorm(1, 0, 0.02);
          }
          while ((child.y < 0.0) | (child.y > 1.0)) slimr_special__;
          return(T);
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:modifyChild() {
          pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          child.setSpatialPosition(p1.pointStopped(pos));
          return(T);
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:modifyChild() {
          pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          child.setSpatialPosition(p1.pointReflected(pos));
          return(T);
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:modifyChild() {
          pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          if (!p1.pointInBounds(pos)) return(F);
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:modifyChild() {
          do
          {
              pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          }
          while (!p1.pointInBounds(pos)) slimr_special__;
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_6:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          p1.deviatePositions(NULL, "reprising", INF, "n", 0.02);
          i1.evaluate(p1);
      }
      
      block_4:fitnessEffect() {
          totalStrength = i1.totalOfNeighborStrengths(individual);
          return(1.1 - totalStrength/p1.individualCount);
      }
      
      block_5:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1);
          i2.setInteractionFunction("n", 1.0, 0.02);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
          inds = sim.subpopulations.individuals;
          competition = i1.totalOfNeighborStrengths(inds);
          inds.fitnessScaling = 1.1 - competition/size(inds);
      }
      
      block_4:2: first() {
          i2.evaluate(p1);
      }
      
      block_5:mateChoice() {
          return(i2.strength(individual));
      }
      
      block_6:modifyChild() {
          do
          {
              pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          }
          while (!p1.pointInBounds(pos)) slimr_special__;
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_7:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 0.3);
          i1.setInteractionFunction("n", 3.0, 0.1);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.individuals.setSpatialPosition(p1.pointUniform(500));
      }
      
      block_3:1: late() {
          i1.evaluate(p1);
          inds = sim.subpopulations.individuals;
          competition = i1.totalOfNeighborStrengths(inds);
          inds.fitnessScaling = 1.1 - competition/size(inds);
      }
      
      block_4:2: first() {
          i2.evaluate(p1);
      }
      
      block_5:mateChoice() {
          neighbors = i2.nearestNeighbors(individual, 3);
          return((size(neighbors) %?% sample(neighbors, 1) %else% float(0)));
      }
      
      block_6:modifyChild() {
          do
          {
              pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          }
          while (!p1.pointInBounds(pos)) slimr_special__;
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_7:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("OPTIMUM", 5.0);
          defineConstant("SIGMA_K", 1.0);
          defineConstant("SIGMA_C", 0.4);
          defineConstant("NORM", dnorm(0.0, mean = 0, sd = SIGMA_C));
          initializeTrait("quant", "a");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 1.0);
          initializeGenomicElementType("g1", c(m1, m2), c(1, 0.01));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-06);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "", reciprocal = T);
          i1.setInteractionFunction("f", 1.0);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1: late() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenotypes = inds.quant;
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, OPTIMUM, SIGMA_K);
          i1.evaluate(p1);
          competition = sapply(inds, "sum(i1.strength(applyValue));");
          effects = 1.0 - competition/size(inds);
          inds.fitnessScaling = inds.fitnessScaling * effects;
      }
      
      block_4:interaction(i1) {
          return(dnorm(exerter.quant, receiver.quant, SIGMA_C)/NORM);
      }
      
      block_5:1:2001 late() {
          if (sim.cycle == 1) cat("  cyc    mean      sd\n");
          if (sim.cycle%%100 == 1) {
              phenotypes = p1.individuals.quant;
              cat(format("%%5d  ", sim.cycle));
              cat(format("%%6.2f  ", mean(phenotypes)));
              cat(format("%%6.2f\n", sd(phenotypes)));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("OPTIMUM", 5.0);
          defineConstant("SIGMA_K", 1.0);
          defineConstant("SIGMA_C", 0.4);
          defineConstant("NORM", dnorm(0.0, mean = 0, sd = SIGMA_C));
          initializeSLiMOptions(dimensionality = "x");
          initializeTrait("quant", "a");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 1.0);
          initializeGenomicElementType("g1", c(m1, m2), c(1, 0.01));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-06);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "x", reciprocal = T, maxDistance = SIGMA_C * 3);
          i1.setInteractionFunction("n", 1.0, SIGMA_C);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.setSpatialBounds(c(0.0, 10.0));
      }
      
      block_3:1: late() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenotypes = inds.quant;
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, OPTIMUM, SIGMA_K);
          inds.x = phenotypes;
          i1.evaluate(p1);
          competition = sapply(inds, "sum(i1.strength(applyValue));");
          effects = 1.0 - competition/size(inds);
          inds.fitnessScaling = inds.fitnessScaling * effects;
      }
      
      block_4:1:2001 late() {
          if (sim.cycle == 1) cat("  cyc    mean      sd\n");
          if (sim.cycle%%100 == 1) {
              phenotypes = p1.individuals.x;
              cat(format("%%5d  ", sim.cycle));
              cat(format("%%6.2f  ", mean(phenotypes)));
              cat(format("%%6.2f\n", sd(phenotypes)));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          defineConstant("OPTIMUM", 5.0);
          defineConstant("SIGMA_K", 1.0);
          defineConstant("SIGMA_C", 0.4);
          defineConstant("SIGMA_M", 0.5);
          defineConstant("NORM", dnorm(0.0, mean = 0, sd = SIGMA_C));
          initializeSLiMOptions(dimensionality = "x");
          initializeTrait("quant", "a");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 1.0);
          initializeGenomicElementType("g1", c(m1, m2), c(1, 0.01));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-06);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "x", reciprocal = T, maxDistance = SIGMA_C * 3);
          i1.setInteractionFunction("n", 1.0, SIGMA_C);
          initializeInteractionType(2, "x", reciprocal = T, maxDistance = SIGMA_M * 3);
          i2.setInteractionFunction("n", 1.0, SIGMA_M);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          p1.setSpatialBounds(c(0.0, 10.0));
      }
      
      block_3:1: late() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenotypes = inds.quant;
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, OPTIMUM, SIGMA_K);
          inds.x = phenotypes;
          i1.evaluate(p1);
          competition = sapply(inds, "sum(i1.strength(applyValue));");
          effects = 1.0 - competition/size(inds);
          inds.fitnessScaling = inds.fitnessScaling * effects;
      }
      
      block_4:2: first() {
          i2.evaluate(p1);
      }
      
      block_5:mateChoice() {
          return(i2.strength(individual));
      }
      
      block_6:1:2001 late() {
          if (sim.cycle == 1) cat("  cyc    mean      sd\n");
          if (sim.cycle%%100 == 1) {
              phenotypes = p1.individuals.x;
              cat(format("%%5d  ", sim.cycle));
              cat(format("%%6.2f  ", mean(phenotypes)));
              cat(format("%%6.2f\n", sd(phenotypes)));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("SIGMA_C", 0.1);
          defineConstant("SIGMA_K", 0.5);
          defineConstant("SIGMA_M", 0.1);
          defineConstant("SLOPE", 1.0);
          defineConstant("N", 500);
          initializeSLiMOptions(dimensionality = "xyz");
          initializeTrait("quant", "a");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 1.0);
          initializeGenomicElementType("g1", c(m1, m2), c(1, 0.1));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-06);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xyz", reciprocal = T, maxDistance = SIGMA_C * 3);
          i1.setInteractionFunction("n", 1.0, SIGMA_C);
          initializeInteractionType(2, "xyz", reciprocal = T, maxDistance = SIGMA_M * 3);
          i2.setInteractionFunction("n", 1.0, SIGMA_M);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
          p1.setSpatialBounds(c(0.0, 0.0, -SLOPE, 1.0, 1.0, SLOPE));
          p1.individuals.setSpatialPosition(p1.pointUniform(N));
          p1.individuals.z = 0.0;
      }
      
      block_3:modifyChild() {
          do
          {
              pos = c(parent1.xy + rnorm(2, 0, 0.005), 0.0);
          }
          while (!p1.pointInBounds(pos)) slimr_special__;
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_4:1: late() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenotypes = inds.quant;
          optima = (inds.x - 0.5) * SLOPE;
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, optima, SIGMA_K);
          inds.z = phenotypes;
          for (ind in inds) {
              hue = ((ind.z + SLOPE)/(SLOPE * 2)) * 0.66;
              ind.color = rgb2color(hsv2rgb(c(hue, 1.0, 1.0)));
          }
          i1.evaluate(p1);
          competition = sapply(inds, "sum(i1.strength(applyValue));");
          effects = 1.0 - competition/size(inds);
          inds.fitnessScaling = inds.fitnessScaling * effects;
      }
      
      block_5:2: first() {
          i2.evaluate(p1);
      }
      
      block_6:mateChoice() {
          return(i2.strength(individual));
      }
      
      block_7:1:5001 late() {
          if (sim.cycle == 1) cat("  cyc    mean      sd\n");
          if (sim.cycle%%100 == 1) {
              phenotypes = p1.individuals.z;
              cat(format("%%5d  ", sim.cycle));
              cat(format("%%6.2f  ", mean(phenotypes)));
              cat(format("%%6.2f\n", sd(phenotypes)));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          defineConstant("SIGMA_C", 0.1);
          defineConstant("SIGMA_K", 0.5);
          defineConstant("SIGMA_M", 0.1);
          defineConstant("N", 500);
          initializeSLiMOptions(dimensionality = "xyz");
          initializeTrait("quant", "a");
          initializeMutationType("m1", NAN, "f", 0.0);
          initializeMutationType("m2", NAN, "n", 0.0, 1.0);
          initializeGenomicElementType("g1", c(m1, m2), c(1, 0.1));
          initializeGenomicElement(g1, 0, 100000 - 1);
          initializeMutationRate(1e-06);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xyz", reciprocal = T, maxDistance = SIGMA_C * 3);
          i1.setInteractionFunction("n", 1.0, SIGMA_C);
          initializeInteractionType(2, "xyz", reciprocal = T, maxDistance = SIGMA_M * 3);
          i2.setInteractionFunction("n", 1.0, SIGMA_M);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", N);
          p1.setSpatialBounds(c(0.0, 0.0, 0.0, 1.0, 1.0, 1.0));
          p1.individuals.setSpatialPosition(p1.pointUniform(N));
          p1.individuals.z = 0.0;
          defineConstant("MAPVALUES", matrix(runif(25, 0, 1), ncol = 5));
          map = p1.defineSpatialMap("map1", "xy", MAPVALUES, interpolate = T, valueRange = c(0.0, 1.0), colors = c("red", "yellow"));
          defineConstant("OPTIMUM", map);
      }
      
      block_3:modifyChild() {
          do
          {
              pos = c(parent1.xy + rnorm(2, 0, 0.005), 0.0);
          }
          while (!p1.pointInBounds(pos)) slimr_special__;
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_4:1: late() {
          inds = sim.subpopulations.individuals;
          sim.demandPhenotype(NULL, "quant");
          phenotypes = inds.quant;
          optimum = OPTIMUM.mapValue(inds.xy);
          inds.fitnessScaling = 1.0 + dnorm(phenotypes, optimum, SIGMA_K);
          inds.z = phenotypes;
          inds.color = OPTIMUM.mapColor(phenotypes);
          i1.evaluate(p1);
          competition = sapply(inds, "sum(i1.strength(applyValue));");
          effects = 1.0 - competition/size(inds);
          inds.fitnessScaling = inds.fitnessScaling * effects;
      }
      
      block_5:2: first() {
          i2.evaluate(p1);
      }
      
      block_6:mateChoice() {
          return(i2.strength(individual));
      }
      
      block_7:10000 late() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy", periodicity = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
          initializeInteractionType("i1", "xy", reciprocal = T, maxDistance = 0.2);
          i1.setInteractionFunction("n", 1.0, 0.1);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 2000);
          p1.individuals.setSpatialPosition(p1.pointUniform(2000));
      }
      
      block_3:late() {
          i1.evaluate(p1);
          focus = sample(p1.individuals, 1);
          s = i1.strength(focus);
          inds = p1.individuals;
          for (i in seqAlong(s)) inds[i] %.% color = rgb2color(c(1.0 - s[i], 1.0 - s[i], s[i]));
          focus.color = "red";
      }
      
      block_4:modifyChild() {
          pos = parent1.spatialPosition + rnorm(2, 0, 0.02);
          child.setSpatialPosition(p1.pointPeriodic(pos));
          return(T);
      }
      
      block_5:1000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeSLiMOptions(dimensionality = "xy");
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 1000);
          p1.individuals.setSpatialPosition(p1.pointUniform(1000));
      }
      
      block_3:late() {
          inds = p1.individuals;
          bounds = p1.spatialBounds;
          density = summarizeIndividuals(inds, c(10, 10), bounds, operation = "individuals.size();", empty = 0.0, perUnitArea = T);
          density = density/max(density);
          p1.defineSpatialMap("density", "xy", density, F, range(density), c("black", "orange", "red"));
      }
      
      block_4:modifyChild() {
          pos = parent1.spatialPosition + rnorm(2, 0, 0.01);
          pos = p1.pointReflected(pos);
          if (runif(1) < p1.spatialMapValue("density", pos)) return(F);
          child.setSpatialPosition(pos);
          return(T);
      }
      
      block_5:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[9]>
      block_init_1:initialize() {
          defineConstant("K", 1000);
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(dimensionality = "xy", periodicity = "xy");
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", K);
          p1.individuals.setSpatialPosition(c(0.0, 0.0));
          p1.individuals.color = rainbow(K);
          do
          {
              m = matrix(rbinom(16, 1, 0.2), ncol = 4, byrow = T);
              m = cbind(m, m[, 0]);
              m = rbind(m, m[0, ]);
          }
          while ((sum(m) == 0) | (sum(m) == 1)) slimr_special__;
          map = p1.defineSpatialMap("habitat", "xy", m, valueRange = c(0, 1), colors = c("black", "white"));
          defineConstant("MAP", map);
      }
      
      block_3:2 late() {
          MAP.interpolate(15, method = "cubic");
      }
      
      block_4:3 late() {
          MAP.rescale();
      }
      
      block_5:4 late() {
          MAP.smooth(0.3, "n", 0.1);
      }
      
      block_6:5 late() {
          MAP.rescale();
      }
      
      block_7:6 late() {
          MAP.interpolate = T;
      }
      
      block_8:10 late() {
          p1.individuals.setSpatialPosition(p1.pointUniform(K));
      }
      
      block_9:11:100000 late() {
          inds = p1.individuals;
          pos = inds.spatialPosition;
          pos = MAP.sampleNearbyPoint(pos, INF, "n", 0.002);
          inds.setSpatialPosition(pos);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(dimensionality = "xy", periodicity = "xy");
          defineConstant("K", 300);
          defineConstant("S", 0.1);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1);
      }
      
      block_2:2: first() {
          i2.evaluate(p1);
      }
      
      block_3:reproduction() {
          mate = i2.nearestNeighbors(individual, 1);
          for (i in seqLen(rpois(1, 0.1))) {
              if (mate.size()) offspring = subpop.addCrossed(individual, mate) else offspring = subpop.addSelfed(individual);
              pos = individual.spatialPosition + rnorm(2, 0, 0.02);
              offspring.setSpatialPosition(p1.pointPeriodic(pos));
          }
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", 1);
          p1.individuals.setSpatialPosition(p1.pointUniform(1));
      }
      
      block_5:early() {
          i1.evaluate(p1);
          inds = p1.individuals;
          competition = i1.totalOfNeighborStrengths(inds);
          competition = (competition + 1)/(PI * S^2);
          inds.fitnessScaling = K/competition;
      }
      
      block_6:late() {
          for (ind in p1.individuals) {
              newPos = ind.spatialPosition + runif(2, -0.01, 0.01);
              ind.setSpatialPosition(p1.pointPeriodic(newPos));
          }
      }
      
      block_7:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(dimensionality = "xy");
          defineConstant("K", 300);
          defineConstant("S", 0.1);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3);
          i1.setInteractionFunction("n", 1.0, S);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1);
      }
      
      block_2:2: first() {
          i2.evaluate(p1);
      }
      
      block_3:reproduction() {
          mate = i2.nearestNeighbors(individual, 1);
          for (i in seqLen(rpois(1, 0.1))) {
              if (mate.size()) offspring = subpop.addCrossed(individual, mate) else offspring = subpop.addSelfed(individual);
              do
              {
                  pos = individual.spatialPosition + rnorm(2, 0, 0.02);
              }
              while (!p1.pointInBounds(pos)) slimr_special__;
              offspring.setSpatialPosition(pos);
          }
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", 1);
          p1.individuals.setSpatialPosition(p1.pointUniform(1));
      }
      
      block_5:early() {
          i1.evaluate(p1);
          inds = p1.individuals;
          competition = i1.localPopulationDensity(inds);
          inds.fitnessScaling = K/competition;
      }
      
      block_6:late() {
          for (ind in p1.individuals) {
              do
              {
                  newPos = ind.spatialPosition + runif(2, -0.01, 0.01);
              }
              while (!p1.pointInBounds(newPos)) slimr_special__;
              ind.setSpatialPosition(newPos);
          }
      }
      
      block_7:10000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(dimensionality = "xy", periodicity = "xy");
          defineConstant("K", 10000);
          defineConstant("S", 0.01);
          defineConstant("HEALTH_S", 0);
          defineConstant("HEALTH_I", 1);
          defineConstant("HEALTH_R", 2);
          defineConstant("FERTILITY", 0.05);
          defineConstant("INFECTIVITY", 4);
          defineConstant("RATE_DEATH", 0.3);
          defineConstant("RATE_CLEAR", 0.05);
          defineConstant("MAX_AGE", 100.0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3);
          i1.setInteractionFunction("n", 1.0, S);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.05);
      }
      
      block_2:2: first() {
          i2.evaluate(p1);
      }
      
      block_3:reproduction() {
          litterSize = rpois(1, FERTILITY);
          if (litterSize) {
              mate = i2.nearestNeighbors(individual, 1);
              if (mate.size()) for (i in seqLen(litterSize)) {
                      offspring = subpop.addCrossed(individual, mate);
                      pos = individual.spatialPosition + rnorm(2, 0, 0.005);
                      offspring.setSpatialPosition(p1.pointPeriodic(pos));
                      offspring.tag = HEALTH_S;
                  }
          }
      }
      
      block_4:1 early() {
          sim.addSubpop("p1", K);
          p1.individuals.setSpatialPosition(p1.pointUniform(K));
          p1.individuals.tag = HEALTH_S;
      }
      
      block_5:100 early() {
          target = p1.sampleIndividuals(1, tag = HEALTH_S);
          target.tag = HEALTH_I;
      }
      
      block_6:early() {
          i1.evaluate(p1);
          inds = p1.individuals;
          competition = i1.totalOfNeighborStrengths(inds);
          competition = (competition + 1)/(2 * PI * S^2);
          inds.fitnessScaling = K/competition;
          age_mortality = sqrt((MAX_AGE - inds.age)/MAX_AGE);
          inds.fitnessScaling = inds.fitnessScaling * age_mortality;
          infected = inds[inds.tag == HEALTH_I];
          for (ind in infected) {
              contacts = i1.drawByStrength(ind, rpois(1, INFECTIVITY));
              for (contact in contacts) {
                  if (contact.tag == HEALTH_S) {
                      strength = i1.strength(ind, contact);
                      if (runif(1) < strength) contact.tag = HEALTH_I;
                  }
              }
              if (runif(1) < RATE_DEATH) ind.fitnessScaling = 0.0;
              if (runif(1) < RATE_CLEAR) ind.tag = HEALTH_R;
          }
      }
      
      block_7:late() {
          inds = p1.individuals;
          for (ind in inds) {
              newPos = ind.spatialPosition + runif(2, -0.005, 0.005);
              ind.setSpatialPosition(p1.pointPeriodic(newPos));
          }
          inds_tags = inds.tag;
          inds[inds_tags == HEALTH_S] %.% color = "green";
          inds[inds_tags == HEALTH_I] %.% color = "red";
          inds[inds_tags == HEALTH_R] %.% color = "blue";
      }
      
      block_8:1:1000 late() {
          tags = p1.individuals.tag;
          cat(sum(tags == HEALTH_S) + ", " + sum(tags == HEALTH_I) + ", " + sum(tags == HEALTH_R) + ", ");
          if ((sum(tags == HEALTH_I) == 0) & (sim.cycle >= 100)) {
              catn("\nLOST in cycle " + sim.cycle);
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeSLiMOptions(dimensionality = "xy");
          initializeSex();
          defineConstant("K", 300);
          defineConstant("S", 0.1);
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = S * 3);
          i1.setInteractionFunction("n", 1.0, S);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 0.1);
          i2.setConstraints("receiver", sex = "F", minAge = 2, maxAge = 4);
          i2.setConstraints("exerter", sex = "M", minAge = 2);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", K);
          p1.individuals.setSpatialPosition(p1.pointUniform(K));
      }
      
      block_3:2: first() {
          i2.evaluate(p1);
      }
      
      block_4:reproduction(NULL, "F") {
          mate = i2.nearestInteractingNeighbors(individual, 1);
          if (mate.size() > 0) subpop.addCrossed(individual, mate, count = rpois(1, 1.5));
      }
      
      block_5:early() {
          inds = p1.individuals;
          ages = inds.age;
          inds4 = inds[ages == 4];
          inds5 = inds[ages == 5];
          inds6 = inds[ages >= 6];
          death4 = (runif(inds4.size()) < 0.1);
          death5 = (runif(inds5.size()) < 0.3);
          sim.killIndividuals(c(inds4[death4], inds5[death5], inds6));
          p1.deviatePositions(NULL, "reprising", INF, "n", 0.02);
          i1.evaluate(p1);
          inds = p1.individuals;
          competition = i1.localPopulationDensity(inds);
          inds.fitnessScaling = K/competition;
      }
      
      block_6:10000 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:species all initialize() {
          initializeSLiMModelType("nonWF");
          initializeInteractionType(1, "xy", reciprocal = T, maxDistance = 1.5);
          initializeInteractionType(2, "xy", reciprocal = T, maxDistance = 3, sexSegregation = "FM");
      }
      
      block_init_2:species resourceNode initialize() {
          initializeSpecies(avatar = "🪣", color = "cornflowerblue");
          initializeSLiMOptions(dimensionality = "xy");
      }
      
      block_init_3:species forager initialize() {
          initializeSpecies(avatar = "🤤", color = "red");
          initializeSLiMOptions(dimensionality = "xy");
          initializeSex();
      }
      
      block_4:1 early() {
          xs = rep(seq(0.5, 100), 100);
          ys = repEach(seq(0.5, 100), 100);
          resourceNode.addSubpop("p1", 10000);
          p1.setSpatialBounds(c(0, 0, 100, 100));
          p1.individuals.x = xs;
          p1.individuals.y = ys;
          p1.individuals.tagF = 10.0;
          forager.addSubpop("p2", 100000);
          p2.setSpatialBounds(p1.spatialBounds);
          p2.individuals.setSpatialPosition(p2.pointUniform(p2.individualCount));
      }
      
      block_5:2: first() {
          i2.evaluate(p2);
      }
      
      block_6:species forager reproduction(NULL, "F") {
          litterSize = rpois(1, 8);
          if (litterSize == 0) return;
          mate = i2.drawByStrength(individual, 1, p2);
          if (size(mate) == 0) return;
          subpop.addCrossed(individual, mate, count = litterSize);
      }
      
      block_7:2:100 early() {
          offspring = p2.subsetIndividuals(maxAge = 0);
          p2.deviatePositions(offspring, "reprising", INF, "n", 1.5);
          i1.evaluate(c(p2, p1));
          p2.individuals.fitnessScaling = 0.0;
          for (node in p1.individuals) {
              f = i1.nearestNeighbors(node, p2.individualCount, p2);
              f.fitnessScaling = f.fitnessScaling + node.tagF/size(f);
          }
          p2.individuals.fitnessScaling = pmin(p2.individuals.fitnessScaling, 1.0);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeTreeSeq();
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 late() {
          sim.treeSeqOutput("./overlay.trees");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "g", -0.01, 1.0);
          initializeMutationType("m3", 1.0, "f", 0.05);
          initializeGenomicElementType("g1", c(m1, m2), c(0.9, 0.1));
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          defineConstant("simID", getSeed());
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m3, 10000);
          defineConstant("PATH", tempdir() + "slim_" + simID + ".trees");
          sim.outputFull(PATH);
      }
      
      block_4:1000:100000 late() {
          if (sim.countOfMutationsOfType(m3) == 0) {
              if (sum(sim.substitutions.mutationType == m3) == 1) {
                  cat(simID + ": FIXED\n");
                  sim.simulationFinished();
              } else {
                  cat(simID + ": LOST - RESTARTING\n");
                  sim.readFromPopulationFile(PATH);
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTreeSeq();
          initializeMutationRate(1e-08);
          initializeMutationType("m2", 0.5, "g", -0.01, 1.0);
          initializeMutationType("m3", 1.0, "f", 0.05);
          initializeGenomicElementType("g1", m2, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          defineConstant("simID", getSeed());
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000 late() {
          inds = sim.subpopulations.individuals;
          inds.setValuesVectorized("X", rdunif(size(inds), 0, 100000));
          inds = sortBy(sim.subpopulations.individuals, "pedigreeID");
          metadataDict = Dictionary("X", inds.getValue("X"), "ids", inds.pedigreeID);
          catn("\nSAVED VALUES:");
          print(inds.getValue("X"));
          target = sample(p1.haplosomes, 1);
          target.addNewDrawnMutation(m3, 10000);
          defineConstant("PATH", tempdir() + "slim_" + simID + ".trees");
          sim.treeSeqOutput(PATH, metadata = metadataDict);
      }
      
      block_4:1000:100000 late() {
          if (sim.countOfMutationsOfType(m3) == 0) {
              if (sum(sim.substitutions.mutationType == m3) == 1) {
                  cat(simID + ": FIXED\n");
                  sim.treeSeqOutput("slim_" + simID + "_FIXED.trees");
                  sim.simulationFinished();
              } else {
                  cat(simID + ": LOST - RESTARTING\n");
                  sim.readFromPopulationFile(PATH);
                  inds = sortBy(sim.subpopulations.individuals, "pedigreeID");
                  inds.setValuesVectorized("X", treeSeqMetadata(PATH) %.% getValue("X"));
                  catn("\nRESTORED VALUES:");
                  print(inds.getValue("X"));
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("N", 10000);
          defineConstant("L", 100000000);
          defineConstant("L0", 200000);
          defineConstant("L1", 1000);
          initializeTreeSeq();
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08, L - 1);
          initializeMutationType("m2", 0.5, "g", -(5/N), 1.0);
          initializeGenomicElementType("g2", m2, 1.0);
          for (start in seq(from = L0, to = L - (L0 + L1), by = (L0 + L1))) initializeGenomicElement(g2, start, (start + L1) - 1);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", N);
      }
      
      block_3:10 * N late() {
          sim.treeSeqOutput("./diversity.trees");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("L", 100000000);
          initializeTreeSeq();
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          sim.addSubpop("p2", 500);
          sim.treeSeqRememberIndividuals(sim.subpopulations.individuals);
          p1.haplosomes.addNewDrawnMutation(m1, asInteger(L * 0.2));
          p2.haplosomes.addNewDrawnMutation(m1, asInteger(L * 0.8));
          sim.addSubpop("p3", 1000);
          p3.setMigrationRates(c(p1, p2), c(0.5, 0.5));
      }
      
      block_3:2 late() {
          p3.setMigrationRates(c(p1, p2), c(0.0, 0.0));
          p1.setSubpopulationSize(0);
          p2.setSubpopulationSize(0);
      }
      
      block_4:2: late() {
          if (sim.mutationsOfType(m1) %.% size() == 0) {
              sim.treeSeqOutput("./admix.trees");
              sim.simulationFinished();
          }
      }
      
      block_5:10000 late() {
          stop("Did not reach fixation of beneficial alleles.");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTreeSeq(checkCoalescence = T);
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1: late() {
          if (sim.treeSeqCoalesced()) {
              catn(sim.cycle + ": COALESCED");
              sim.simulationFinished();
          }
      }
      
      block_4:100000 late() {
          catn("NO COALESCENCE BY CYCLE 100000");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          initializeTreeSeq(checkCoalescence = T);
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1: late() {
          if (sim.treeSeqCoalesced()) {
              catn(community.tick + ": COALESCED");
              defineConstant("COALESCE", community.tick);
              community.deregisterScriptBlock(self);
          }
      }
      
      block_4:COALESCE + 100 late() {
          catn(community.tick + ": FINISHED");
          sim.simulationFinished();
      }
      
      block_5:100000 late() {
          catn("NO COALESCENCE BY CYCLE 100000");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeTreeSeq();
          initializeMutationRate(1e-10);
          initializeMutationType("m1", 0.5, "g", 0.1, 0.1);
          initializeMutationType("m2", 0.5, "g", -0.1, 0.1);
          initializeGenomicElementType("g1", c(m1, m2), c(1.0, 1.0));
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:20000 late() {
          sim.treeSeqOutput("./selcoeff.trees");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTreeSeq();
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          initializeGenomicElementType("g1", m2, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.readFromPopulationFile("coalasex.trees");
          target = sample(sim.subpopulations.haplosomes, 1);
          target.addNewDrawnMutation(m2, 10000);
      }
      
      block_3:1: late() {
          if (sim.mutationsOfType(m2) %.% size() == 0) {
              print(sim.substitutions.size() %?% "FIXED" %else% "LOST");
              sim.treeSeqOutput("coalasex_II.trees");
              sim.simulationFinished();
          }
      }
      
      block_4:2000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:initialize() {
          initializeSLiMModelType("nonWF");
          initializeTreeSeq();
          initializeSex();
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.convertToSubstitution = T;
          initializeGenomicElementType("g1", m2, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:reproduction(NULL, "F") {
          subpop.addCrossed(individual, subpop.sampleIndividuals(1, sex = "M"));
      }
      
      block_3:1 early() {
          sim.readFromPopulationFile("coalsex.trees");
      }
      
      block_4:early() {
          p0.fitnessScaling = 5000/p0.individualCount;
      }
      
      block_5:1: late() {
          if (sim.mutationsOfType(m2) %.% size() == 0) {
              print(sim.substitutions.size() %?% "FIXED" %else% "LOST");
              sim.treeSeqOutput("coalsex_II.trees");
              sim.simulationFinished();
          }
      }
      
      block_6:2000 early() {
          sim.simulationFinished();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeTreeSeq(simplificationRatio = INF, timeUnit = "generations");
          initializeMutationRate(0);
          initializeMutationType("m2", 0.5, "f", 1.0);
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", m2, 1);
          initializeGenomicElement(g1, 0, 1000000 - 1);
          initializeRecombinationRate(3e-10);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 100000);
      }
      
      block_3:100 late() {
          sample(p1.haplosomes, 1) %.% addNewDrawnMutation(m2, 500000);
      }
      
      block_4:100:10000 late() {
          mut = sim.mutationsOfType(m2);
          if (mut.size() != 1) stop(sim.cycle + ": LOST") else if (sum(sim.mutationFrequencies(NULL, mut)) == 1.0) {
              sim.treeSeqOutput("decap.trees");
              sim.simulationFinished();
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          setSeed(0);
          initializeTreeSeq(simplificationInterval = 1000);
          initializeMutationRate(0);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 100000000 - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 10000);
      }
      
      block_3:50001 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 1000000);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(1e-07));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 10);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(2.5e-05));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          c = sim.chromosomes;
          catn("Ancestral: " + c.ancestralNucleotides());
          catn("Ancestral: " + paste(c.ancestralNucleotides(format = "char")));
          catn("Ancestral: " + paste(c.ancestralNucleotides(format = "integer")));
          catn("positions: " + paste(0:(L - 1)));
          catn();
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 late() {
          catn("Fixed:     " + paste(sim.substitutions.nucleotide));
          catn("Fixed:     " + paste(sim.substitutions.nucleotideValue));
          catn("positions: " + paste(sim.substitutions.position));
          catn();
          c = sim.chromosomes;
          catn("Ancestral: " + c.ancestralNucleotides());
          catn("Ancestral: " + paste(c.ancestralNucleotides(format = "char")));
          catn("Ancestral: " + paste(c.ancestralNucleotides(format = "integer")));
          catn("positions: " + paste(0:(L - 1)));
          catn();
          g = p1.haplosomes[0];
          catn("SNPs:      " + paste(g.mutations.nucleotide));
          catn("SNPs:      " + paste(g.mutations.nucleotideValue));
          catn("positions: " + paste(g.mutations.position));
          catn();
          catn("Derived:   " + g.nucleotides());
          catn("Derived:   " + paste(g.nucleotides(format = "char")));
          catn("Derived:   " + paste(g.nucleotides(format = "integer")));
          catn("positions: " + paste(0:(L - 1)));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 10);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(2.5e-05));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:5000 late() {
          g = p1.sampleIndividuals(5) %.% haplosomes;
          g.outputHaplosomesToVCF(simplifyNucleotides = F);
          g.outputHaplosomesToVCF(simplifyNucleotides = T);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 100000);
          defineConstant("mu", 7.5e-06);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          mm = mm16To256(mmJukesCantor(mu/3));
          xcg = c("ACG", "CCG", "GCG", "TCG");
          xcg_codons = nucleotidesToCodons(paste0(xcg));
          mm[xcg_codons, 3] = mm[xcg_codons, 3] * 20;
          cgx = c("CGA", "CGC", "CGG", "CGT");
          cgx_codons = nucleotidesToCodons(paste0(cgx));
          mm[cgx_codons, 0] = mm[cgx_codons, 0] * 20;
          initializeGenomicElementType("g1", m1, 1.0, mutationMatrix = mm);
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 10);
      }
      
      block_3:1:10000000 early() {
          if (sim.cycle%%10000 == 1) {
              cat(sim.cycle + ": ");
              print(nucleotideFrequencies(sim.chromosomes.ancestralNucleotides()));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 100000);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeMutationType("m2", 0.5, "f", 0.1);
          m2.convertToSubstitution = F;
          m2.color = "red";
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(1e-07));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 500);
          sample(p1.haplosomes, 10) %.% addNewDrawnMutation(m2, 20000);
      }
      
      block_3:2000 late() {
          print(sim.mutationsOfType(m2));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(300000));
          mm = mmJukesCantor(2.5e-08);
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeMutationTypeNuc("m2", 0.1, "g", -0.03, 0.2);
          initializeGenomicElementType("g1", c(m1, m2), c(3, 3), mm);
          initializeGenomicElementType("g2", c(m1, m2), c(5, 1), mm);
          initializeRecombinationRate(1e-08);
          types = rep(c(g1, g2), 100000);
          starts = repEach(seqLen(100000) * 3, 2) + rep(c(0, 2), 100000);
          ends = starts + rep(c(1, 0), 100000);
          initializeGenomicElement(types, starts, ends);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1000000 late() {
          sub = sim.substitutions;
          pos3 = (sub.position%%3 == 2);
          pos12 = !pos3;
          catn(size(sub) + " substitutions occurred.");
          catn(mean(sub.mutationType == m1) * 100 + "%% are neutral.");
          catn(mean(sub.mutationType == m2) * 100 + "%% are non-neutral.");
          catn();
          catn(size(sub[pos12]) + " substitutions are at position 1 or 2.");
          catn(mean(sub[pos12] %.% mutationType == m1) * 100 + "%% are neutral.");
          catn(mean(sub[pos12] %.% mutationType == m2) * 100 + "%% are non-neutral.");
          catn();
          catn(size(sub[pos3]) + " substitutions are at position 3.");
          catn(mean(sub[pos3] %.% mutationType == m1) * 100 + "%% are neutral.");
          catn(mean(sub[pos3] %.% mutationType == m2) * 100 + "%% are non-neutral.");
          catn();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[5]>
      block_init_1:initialize() {
          defineConstant("L", 10000);
          defineConstant("EFF", c(1.0, 0.1, 1.5, 3.0));
          initializeSLiMOptions(nucleotideBased = T);
          seq = randomNucleotides(100) + "A" + randomNucleotides(10000 - 101);
          initializeAncestralNucleotides(seq);
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(2.5e-07));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:late() {
          if (sum(sim.mutations.position == 100) == 0) s1.active = 0;
      }
      
      block_4:s1 fitnessEffect() {
          nuc1 = individual.haploidGenome1.nucleotides(100, 100, format = "integer");
          nuc2 = individual.haploidGenome2.nucleotides(100, 100, format = "integer");
          return(EFF[nuc1] * EFF[nuc2]);
      }
      
      block_5:10000 late() {
          subs = sim.substitutions[sim.substitutions.position == 100];
          for (sub in subs) catn("Sub to " + sub.nucleotide + " in " + sub.fixationTick);
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("L", 10000);
          defineConstant("TAA", nucleotidesToCodons("TAA"));
          defineConstant("TAG", nucleotidesToCodons("TAG"));
          defineConstant("TGA", nucleotidesToCodons("TGA"));
          defineConstant("STOP", c(TAA, TAG, TGA));
          defineConstant("NONSTOP", (0:63)[match(0:63, STOP) < 0]);
          codons = sample(NONSTOP, 194, replace = T);
          seq1 = randomNucleotides(253);
          seq2 = paste0(codonsToNucleotides(codons, format = "char")[0:417]);
          seq3 = randomNucleotides(200);
          seq4 = paste0(codonsToNucleotides(codons, format = "char")[418:581]);
          seq5 = randomNucleotides(L - 1035);
          seq = seq1 + seq2 + seq3 + seq4 + seq5;
          catn("Initial AA sequence: " + codonsToAminoAcids(codons));
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(seq);
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(2.5e-06));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:fitnessEffect() {
          for (g in individual.haplosomes) {
              seq = g.nucleotides(253, 670) + g.nucleotides(871, 1034);
              codons = nucleotidesToCodons(seq);
              if (sum(match(codons, STOP) >= 0)) return(0.0);
          }
          return(1.0);
      }
      
      block_4:100000 late() {
          catn(sim.substitutions.size() + " fixed mutations.");
          as1 = sim.chromosomes.ancestralNucleotides(253, 670, "integer");
          as2 = sim.chromosomes.ancestralNucleotides(871, 1034, "integer");
          as = c(as1, as2);
          codons = nucleotidesToCodons(as);
          catn("Final AA sequence: " + codonsToAminoAcids(codons));
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 100000);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          m1.color = "black";
          initializeGenomicElementType("g1", m1, 1.0, mmKimura(1.8e-07, 6e-08));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
          ends = c(sort(sample(0:(L - 2), 99)), L - 1);
          multipliers = rlnorm(100, 0.0, 0.75);
          initializeHotspotMap(multipliers, ends);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 100000);
          defineConstant("alpha", 2.5e-06);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(alpha));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-05);
          initializeGeneConversion(0.7, 1500, 0.8, 0.1);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:1:500001 early() {
          if (sim.cycle%%1000 == 1) {
              cat(sim.cycle + ": ");
              print(nucleotideFrequencies(sim.chromosomes.ancestralNucleotides()));
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          initializeSLiMOptions(nucleotideBased = T);
          length = initializeAncestralNucleotides("hs37d5_chr22_patched.fa");
          defineConstant("L", length);
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeMutationTypeNuc("m2", 0.5, "f", 0.0);
          m2.color = "red";
          m2.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(0.0));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 late() {
          sim.addSubpop("p1", 99);
          p1.haplosomes.readHaplosomesFromVCF("chr22_filtered.recode.vcf", m1);
          p1.setSubpopulationSize(1000);
      }
      
      block_3:5 late() {
          mut = sample(sim.mutations, 1);
          mut.setMutationType(m2);
          mut.setEffectSizeForTrait(NULL, 0.5);
      }
      
      block_4:1:2000 late() {
          mut = sim.mutationsOfType(m2);
          if (mut.size()) {
              f = sim.mutationFrequencies(p1, mut);
              catn(sim.cycle + ": " + sim.mutations.size() + ", f = " + f);
              if (f == 1.0) {
                  catn("\nFIXED in cycle " + sim.cycle);
                  catn(sim.substitutions.size() + " substitutions.");
                  catn(paste(sim.substitutions.nucleotide));
                  sim.simulationFinished();
              }
          } else {
              catn(sim.cycle + ": " + sim.mutations.size());
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:initialize() {
          defineConstant("L", 100000);
          initializeSLiMOptions(nucleotideBased = T);
          initializeTreeSeq();
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(1e-06));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-06);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 1000);
      }
      
      block_3:1000 late() {
          sim.treeSeqOutput("recipe_nucleotides.trees");
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:initialize() {
          defineConstant("L", 1000000);
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          m1.convertToSubstitution = F;
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(1e-07/3));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
          defineConstant("MUTS", Dictionary());
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:mutation() {
          pos = mut.position;
          if (mut.nucleotide == sim.chromosomes.ancestralNucleotides(pos, pos)) return(NULL);
          key = mut.nucleotide + pos;
          m = MUTS.getValue(key);
          if (isNULL(m)) {
              MUTS.setValue(key, mut);
              return(T);
          }
          return(m);
      }
      
      block_4:20000 late() {
          for (pos in unique(sim.mutations.position, preserveOrder = F)) {
              muts = sim.subsetMutations(position = pos);
              nucs = muts.nucleotide;
              ancestral = sim.chromosomes.ancestralNucleotides(pos, pos);
              dups = (size(nucs) != size(unique(nucs)));
              backs = any(nucs == ancestral);
              if (dups | backs) {
                  cat(pos + " : (" + ancestral + ") " + paste(nucs));
                  if (dups) cat("     DUPLICATES!");
                  if (backs) cat("     BACK-MUTATION!");
                  catn();
              }
          }
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[3]>
      block_init_1:species sim initialize() {
          initializeMutationRate(1e-07);
          initializeMutationType("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 99999);
          initializeRecombinationRate(1e-08);
      }
      
      block_2:1 early() {
          sim.addSubpop("p1", 500);
      }
      
      block_3:2000 late() {
          sim.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[4]>
      block_init_1:species fox initialize() {
          initializeSpecies(tickModulo = 3, tickPhase = 5, avatar = "🦊");
      }
      
      block_init_2:species mouse initialize() {
          initializeSpecies(tickModulo = 1, tickPhase = 1, avatar = "🐭");
      }
      
      block_3:1 early() {
          fox.addSubpop("p1", 50);
          mouse.addSubpop("p2", 500);
      }
      
      block_4:2000 late() {
          fox.outputFixedMutations();
          mouse.outputFixedMutations();
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[6]>
      block_init_1:species all initialize() {
          defineConstant("K", 100);
          defineConstant("R", log(20));
          defineConstant("A", 0.015);
          defineConstant("S", 10^2);
          defineConstant("N0_host", asInteger((135.6217 + 0.01) * S));
          defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S));
      }
      
      block_init_2:species host initialize() {
          initializeSpecies(avatar = "🐛", color = "cornflowerblue");
      }
      
      block_init_3:species parasitoid initialize() {
          initializeSpecies(avatar = "🦟", color = "red");
      }
      
      block_4:1 early() {
          host.addSubpop("p1", N0_host);
          parasitoid.addSubpop("p2", N0_parasitoid);
      }
      
      block_5:late() {
          x1 = p1.individualCount/S;
          x2 = p2.individualCount/S;
          x1_prime = x1 * exp(R - x1/K - A * x2);
          x2_prime = x1 * (1 - exp(-A * x2));
          p1.setSubpopulationSize(asInteger(round(S * x1_prime)));
          p2.setSubpopulationSize(asInteger(round(S * x2_prime)));
      }
      
      block_6:250 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[10]>
      block_init_01:species all initialize() {
          defineConstant("K", 100);
          defineConstant("R", log(20));
          defineConstant("A", 0.015);
          defineConstant("S", 10^2);
          defineConstant("N0_host", asInteger((135.6217 + 0.01) * S));
          defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S));
          initializeSLiMModelType("nonWF");
      }
      
      block_init_02:species host initialize() {
          initializeSpecies(avatar = "🐛", color = "cornflowerblue");
      }
      
      block_init_03:species parasitoid initialize() {
          initializeSpecies(avatar = "🦟", color = "red");
      }
      
      block_04:first() {
          hosts = host.subpopulations.individuals;
          parasitoids = parasitoid.subpopulations.individuals;
          x1 = hosts.size()/S;
          x2 = parasitoids.size()/S;
          parasitoids.tag = 0;
          P_parasitized = 1 - exp(-A * x2);
          killed = rbinom(hosts.size(), 1, P_parasitized);
          hosts.tag = killed;
          hunters = sample(parasitoids, sum(killed), replace = T);
          for (hunter in hunters) hunter.tag = hunter.tag + 1;
          survivors = hosts[killed == 0];
          P_survives = exp(-x1/K);
          survived = rbinom(survivors.size(), 1, P_survives);
          dead = survivors[survived == 0];
          dead.tag = 1;
      }
      
      block_05:species host reproduction() {
          if (individual.tag != 0) return;
          litterSize = rpois(1, exp(R));
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_06:species parasitoid reproduction() {
          litterSize = individual.tag;
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_07:1 early() {
          host.addSubpop("p1", N0_host);
          parasitoid.addSubpop("p2", N0_parasitoid);
      }
      
      block_08:species host survival() {
          return((individual.age == 0));
      }
      
      block_09:species parasitoid survival() {
          return((individual.age == 0));
      }
      
      block_10:250 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[8]>
      block_init_1:species all initialize() {
          defineConstant("K", 100);
          defineConstant("R", log(20));
          defineConstant("A", 0.015);
          defineConstant("S", 10^2);
          defineConstant("N0_host", asInteger((135.6217 + 0.01) * S));
          defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S));
          initializeSLiMModelType("nonWF");
      }
      
      block_init_2:species host initialize() {
          initializeSpecies(avatar = "🐛", color = "cornflowerblue");
      }
      
      block_init_3:species parasitoid initialize() {
          initializeSpecies(avatar = "🦟", color = "red");
      }
      
      block_4:species host reproduction() {
          litterSize = rpois(1, exp(R));
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_5:species parasitoid reproduction() {
          litterSize = individual.tag;
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_6:1 early() {
          host.addSubpop("p1", N0_host);
          parasitoid.addSubpop("p2", N0_parasitoid);
      }
      
      block_7:early() {
          hosts = host.subpopulations.individuals;
          parasitoids = parasitoid.subpopulations.individuals;
          host_age = hosts.age;
          hosts[host_age > 0] %.% fitnessScaling = 0.0;
          parasitoid_age = parasitoids.age;
          parasitoids[parasitoid_age > 0] %.% fitnessScaling = 0.0;
          hosts = hosts[host_age == 0];
          parasitoids = parasitoids[parasitoid_age == 0];
          x1 = hosts.size()/S;
          x2 = parasitoids.size()/S;
          parasitoids.tag = 0;
          P_parasitized = 1 - exp(-A * x2);
          luck = rbinom(hosts.size(), 1, P_parasitized);
          dead = hosts[luck == 1];
          dead.fitnessScaling = 0.0;
          hunters = sample(parasitoids, dead.size(), replace = T);
          for (hunter in hunters) hunter.tag = hunter.tag + 1;
          hosts = hosts[luck == 0];
          P_survives = exp(-x1/K);
          luck = rbinom(hosts.size(), 1, P_survives);
          dead = hosts[luck == 0];
          dead.fitnessScaling = 0.0;
      }
      
      block_8:250 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[10]>
      block_init_01:species all initialize() {
          defineConstant("K", 100);
          defineConstant("R", log(20));
          defineConstant("A", 0.015);
          defineConstant("SIDE", 10);
          defineConstant("S", SIDE * SIDE);
          defineConstant("N0_host", asInteger((135.6217 + 0.01) * S));
          defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S));
          defineConstant("S_P", 0.5);
          defineConstant("S_H", 0.2);
          defineConstant("D_H", 0.2);
          defineConstant("CROSS_SCRIPT", "subpop.addCrossed(individual, mate);");
          initializeSLiMModelType("nonWF");
          initializeInteractionType(1, "xy", maxDistance = S_P);
          i1.setInteractionFunction("l", 1.0);
          initializeInteractionType(2, "xy", maxDistance = S_H);
          i2.setInteractionFunction("l", 1.0);
      }
      
      block_init_02:species host initialize() {
          initializeSpecies(avatar = "🐛", color = "cornflowerblue");
          initializeSLiMOptions(dimensionality = "xy");
      }
      
      block_init_03:species parasitoid initialize() {
          initializeSpecies(avatar = "🦟", color = "red");
          initializeSLiMOptions(dimensionality = "xy");
      }
      
      block_04:2: first() {
          host_pop = host.subpopulations;
          hosts = host_pop.individuals;
          parasitoid_pop = parasitoid.subpopulations;
          parasitoids = parasitoid_pop.individuals;
          i1.evaluate(c(host_pop, parasitoid_pop));
          i2.evaluate(host_pop);
          parasitoid_density_byhost = i1.localPopulationDensity(hosts, parasitoid_pop);
          parasitoids.tag = 0;
          parasitoids.setValue("PREY_POS", NULL);
          P_parasitized_byhost = 1 - exp(-A * parasitoid_density_byhost);
          killed = (runif(hosts.size()) < P_parasitized_byhost);
          hosts.tag = asInteger(killed);
          preys = hosts[killed];
          for (prey in preys) {
              hunter = i1.drawByStrength(prey, 1, parasitoid_pop);
              preyPos = prey.spatialPosition;
              preyPos = c(hunter.getValue("PREY_POS"), preyPos);
              hunter.tag = hunter.tag + 1;
              hunter.setValue("PREY_POS", preyPos);
          }
          unhunted = hosts[!killed];
          host_density_by_unhunted = i2.localPopulationDensity(unhunted, host_pop);
          P_survives_by_unhunted = exp(-host_density_by_unhunted/K);
          survived = (runif(unhunted.size()) < P_survives_by_unhunted);
          dead = unhunted[!survived];
          dead.tag = 1;
      }
      
      block_05:species host reproduction() {
          if (individual.tag != 0) return;
          mate = i2.drawByStrength(individual);
          if (mate.size()) {
              litterSize = rpois(1, exp(R));
              if (litterSize > 0) {
                  offspring = sapply(seqLen(litterSize), CROSS_SCRIPT);
                  positions = rep(individual.spatialPosition, litterSize);
                  positions = positions + rnorm(litterSize * 2, 0, D_H);
                  positions = p1.pointReflected(positions);
                  offspring.setSpatialPosition(positions);
              }
          }
      }
      
      block_06:species parasitoid reproduction() {
          litterSize = individual.tag;
          if (litterSize > 0) {
              mate = i1.drawByStrength(individual);
              if (mate.size()) {
                  offspring = sapply(seqLen(litterSize), CROSS_SCRIPT);
                  offspring.setSpatialPosition(individual.getValue("PREY_POS"));
              }
          }
      }
      
      block_07:1 early() {
          host.addSubpop("p1", N0_host);
          p1.setSpatialBounds(c(0, 0, SIDE, SIDE));
          p1.individuals.setSpatialPosition(p1.pointUniform(N0_host));
          parasitoid.addSubpop("p2", N0_parasitoid);
          p2.setSpatialBounds(c(0, 0, SIDE, SIDE));
          p2.individuals.setSpatialPosition(p2.pointUniform(N0_parasitoid));
      }
      
      block_08:species host survival() {
          return((individual.age == 0));
      }
      
      block_09:species parasitoid survival() {
          return((individual.age == 0));
      }
      
      block_10:250 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[9]>
      block_init_1:species all initialize() {
          defineConstant("K", 100);
          defineConstant("R", log(20));
          defineConstant("A", 0.015);
          defineConstant("S", 10^2);
          defineConstant("N0_host", asInteger((135.6217 + 0.01) * S));
          defineConstant("N0_parasitoid", asInteger((109.301 + 0.01) * S));
          defineConstant("S_M", 1.0);
          defineConstant("S_S", 2.0);
          initializeSLiMModelType("nonWF");
      }
      
      block_init_2:species host initialize() {
          initializeSpecies(avatar = "🐛", color = "cornflowerblue");
          initializeTrait("smell", "a");
          initializeMutationType("m1", NAN, "n", 0.0, 0.1) %.% convertToSubstitution = T;
          initializeGenomicElementType("g1", m1, 1.0);
          initializeGenomicElement(g1, 0, 9999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_init_3:species parasitoid initialize() {
          initializeSpecies(avatar = "🦟", color = "red");
          initializeTrait("target", "a");
          initializeMutationType("m2", NAN, "n", 0.0, 0.1) %.% convertToSubstitution = T;
          initializeGenomicElementType("g2", m2, 1.0);
          initializeGenomicElement(g2, 0, 9999);
          initializeMutationRate(1e-07);
          initializeRecombinationRate(1e-08);
      }
      
      block_4:2: first() {
          hosts = host.subpopulations.individuals;
          parasitoids = parasitoid.subpopulations.individuals;
          x1 = hosts.size()/S;
          x2 = parasitoids.size()/S;
          host_smells = hosts.smell;
          parasitoid_targets = parasitoids.target;
          mean_parasitoid_target = mean(parasitoid_targets);
          scale = dnorm(0.0, 0.0, S_M);
          host_match = dnorm(host_smells, mean_parasitoid_target, S_M)/scale;
          parasitoids.tag = 0;
          P_parasitized_byhost = 1 - exp(-A * x2 * host_match);
          killed = rbinom(hosts.size(), 1, P_parasitized_byhost);
          hosts.tag = killed;
          hunters = sapply(hosts[killed == 1], "sample(parasitoids, 1, " + "weights=dnorm(applyValue.smell - parasitoid_targets, 0.0, S_M));");
          for (hunter in hunters) hunter.tag = hunter.tag + 1;
          survivors = hosts[killed == 0];
          P_survives = exp(-x1/K);
          survived = rbinom(survivors.size(), 1, P_survives);
          dead = survivors[survived == 0];
          dead.tag = 1;
      }
      
      block_5:species host reproduction() {
          if (individual.tag != 0) return;
          litterSize = rpois(1, exp(R));
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_6:species parasitoid reproduction() {
          litterSize = individual.tag;
          if (litterSize > 0) {
              mate = subpop.sampleIndividuals(1, exclude = individual);
              for (i in seqLen(litterSize)) subpop.addCrossed(individual, mate);
          }
      }
      
      block_7:1 early() {
          host.addSubpop("p1", N0_host);
          parasitoid.addSubpop("p2", N0_parasitoid);
          log = community.createLogFile("host-parasite log.txt", logInterval = 1);
          log.addTick();
          log.addPopulationSize(host);
          log.addMeanSDColumns("host", "p1.individuals.smell;");
          log.addPopulationSize(parasitoid);
          log.addMeanSDColumns("parasitoid", "p2.individuals.target;");
      }
      
      block_8:early() {
          scale = dnorm(0.0, 0.0, S_S);
          host.demandPhenotype(NULL, NULL);
          hosts = host.subpopulations.individuals;
          phenotypes = hosts.smell;
          hosts.fitnessScaling = dnorm(phenotypes, 0.0, S_S)/scale;
          parasitoid.demandPhenotype(NULL, NULL);
          parasitoids = parasitoid.subpopulations.individuals;
          phenotypes = parasitoids.target;
          parasitoids.fitnessScaling = dnorm(phenotypes, 0.0, S_S)/scale;
          hosts[hosts.age > 0] %.% fitnessScaling = 0.0;
          parasitoids[parasitoids.age > 0] %.% fitnessScaling = 0.0;
      }
      
      block_9:10000 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[7]>
      block_init_1:species all initialize() {
          defineConstant("L", 1);
      }
      
      block_init_2:species host initialize() {
          initializeSpecies(avatar = "🦌");
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m1", 0.5, "f", 0.0);
          initializeGenomicElementType("g1", m1, 1.0, mmJukesCantor(0.001));
          initializeGenomicElement(g1, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_init_3:species parasite initialize() {
          initializeSpecies(avatar = "🐛");
          initializeSLiMOptions(nucleotideBased = T);
          initializeAncestralNucleotides(randomNucleotides(L));
          initializeMutationTypeNuc("m2", 0.5, "f", 0.0);
          initializeGenomicElementType("g2", m2, 1.0, mmJukesCantor(0.001));
          initializeGenomicElement(g2, 0, L - 1);
          initializeRecombinationRate(1e-08);
      }
      
      block_4:function (float$)nucleotideFreq(o<Species>$ species, s$ nuc) {
          nucs = species.subpopulations.individuals.haplosomes.nucleotides();
          return(mean(nucs == nuc));
      }
      
      block_5:1 early() {
          host.addSubpop("p0", 1000);
          parasite.addSubpop("p1", 1000);
          log = community.createLogFile("host-parasite log.txt", logInterval = 1);
          log.addTick();
          log.addCustomColumn("hA", "nucleotideFreq(host, 'A');");
          log.addCustomColumn("hC", "nucleotideFreq(host, 'C');");
          log.addCustomColumn("hG", "nucleotideFreq(host, 'G');");
          log.addCustomColumn("hT", "nucleotideFreq(host, 'T');");
          log.addCustomColumn("pA", "nucleotideFreq(parasite, 'A');");
          log.addCustomColumn("pC", "nucleotideFreq(parasite, 'C');");
          log.addCustomColumn("pG", "nucleotideFreq(parasite, 'G');");
          log.addCustomColumn("pT", "nucleotideFreq(parasite, 'T');");
      }
      
      block_6:late() {
          parasites = p1.individuals;
          chosen_hosts = sample(p0.individuals, size(parasites), replace = T);
          for (p in slimr_zip(parasites, h = chosen_hosts)) {
              all_nucleotides = c(p, h) %.% haplosomes.nucleotides();
              if (size(unique(all_nucleotides, preserveOrder = F)) == 1) {
                  p.fitnessScaling = 1.5 * p.fitnessScaling;
                  h.fitnessScaling = 0.5 * h.fitnessScaling;
              }
          }
      }
      
      block_7:2000 late() {
          ;
      }

---

    Code
      print(slim_scripts[[i]])
    Output
      <slimr_script[13]>
      block_init_01:species all initialize() {
          initializeSLiMModelType("nonWF");
          defineConstant("K_MONKEY", 100);
          defineConstant("F_MONKEY", 3.0);
          defineConstant("G_MONKEY", 20);
          defineConstant("P_TRANSMISSION", 1e-04);
          defineConstant("SUPPRESSION_μ", 30000);
          defineConstant("SUPPRESSION_σ", 10000);
          defineConstant("SUPPRESSION_STRENGTH", 0.4);
          defineConstant("DEATH", 100000);
      }
      
      block_init_02:species monkey initialize() {
          initializeSpecies(tickModulo = G_MONKEY, avatar = "🐵", color = "tan3");
          initializeSLiMOptions(keepPedigrees = T);
          initializeSex();
      }
      
      block_init_03:species pathogen initialize() {
          initializeSpecies(avatar = "🦠", color = "chartreuse3");
      }
      
      block_04:ticks all 2: first() {
          if (p1.individualCount == 0) stop(monkey.avatar + " extinct");
          if (pathogen.subpopulations.size() == 0) stop(pathogen.avatar + " extinct");
      }
      
      block_05:species monkey reproduction(p1, "F") {
          litterSize = rpois(1, F_MONKEY);
          for (i in seqLen(litterSize)) {
              mate = subpop.sampleIndividuals(1, sex = "M");
              subpop.addCrossed(individual, mate);
          }
      }
      
      block_06:species pathogen reproduction() {
          subpop.addCloned(individual);
      }
      
      block_07:ticks all 1 early() {
          monkey.addSubpop("p1", K_MONKEY);
          initial_hosts = p1.sampleIndividuals(5, replace = F);
          pathogen.tag = 3;
          for (initial_host in initial_hosts) {
              pathogen_subpop = pathogen.addSubpop(pathogen.tag, 1);
              pathogen_subpop.tag = initial_host.pedigreeID;
              pathogen.tag = pathogen.tag + 1;
          }
          logfile = community.createLogFile("host_pathogen_log.csv", logInterval = 1);
          logfile.addTick();
          logfile.addSubpopulationSize(p1);
          logfile.addPopulationSize(pathogen);
          logfile.addCustomColumn("host_count", "pathogen.subpopulations.size();");
          logfile.addMeanSDColumns("monkeyAge", "p1.individuals.age;");
      }
      
      block_08:ticks monkey early() {
          p1.fitnessScaling = K_MONKEY/p1.individualCount;
      }
      
      block_09:ticks all early() {
          if (p1.individualCount > 1) {
              pathogenSubpops = pathogen.subpopulations;
              allPathogens = pathogenSubpops.individuals;
              isTransmitted = (rbinom(allPathogens.size(), 1, P_TRANSMISSION) == 1);
              moving = allPathogens[isTransmitted];
              for (ind in moving) {
                  hostID = ind.subpopulation.tag;
                  currentHost = monkey.individualsWithPedigreeIDs(hostID);
                  newHost = p1.sampleIndividuals(1, exclude = currentHost);
                  newHostID = newHost.pedigreeID;
                  newSubpop = pathogenSubpops[pathogenSubpops.tag == newHostID];
                  if (newSubpop.size() == 0) {
                      newSubpop = pathogen.addSubpop(pathogen.tag, 0);
                      pathogen.tag = pathogen.tag + 1;
                      newSubpop.tag = newHostID;
                      pathogenSubpops = c(pathogenSubpops, newSubpop);
                  }
                  newSubpop.takeMigrants(ind);
              }
          }
      }
      
      block_10:ticks all early() {
          suppress_scale = SUPPRESSION_STRENGTH/dnorm(0.0, 0.0, SUPPRESSION_σ);
          for (pathogenSubpop in pathogen.subpopulations) {
              popsize = asFloat(pathogenSubpop.individualCount);
              P_supp = (dnorm(popsize, SUPPRESSION_μ, SUPPRESSION_σ) * suppress_scale);
              P_death = popsize/DEATH;
              if (runif(1) < P_supp) {
                  pathogenSubpop.removeSubpopulation();
              } else if (runif(1) < P_death) {
                  host = monkey.individualsWithPedigreeIDs(pathogenSubpop.tag);
                  monkey.killIndividuals(host);
                  pathogenSubpop.removeSubpopulation();
              }
          }
      }
      
      block_11:ticks all early() {
          pathogenSubpops = pathogen.subpopulations;
          for (host in p1.individuals) {
              hostID = host.pedigreeID;
              pathogenSubpop = pathogenSubpops[pathogenSubpops.tag == hostID];
              if (pathogenSubpop.size() == 1) {
                  pathogenCount = pathogenSubpop.individualCount;
                  hue = max(0.0, 1.0 - pathogenCount/DEATH) * 0.15;
                  host.color = rgb2color(hsv2rgb(c(hue, 1, 1)));
              } else host.color = "cornflowerblue";
          }
      }
      
      block_12:species monkey survival(p1) {
          if (!surviving) {
              hostID = individual.pedigreeID;
              pathogenSubpops = pathogen.subpopulations;
              pathogenSubpop = pathogenSubpops[pathogenSubpops.tag == hostID];
              pathogenSubpop.removeSubpopulation();
          }
          return(NULL);
      }
      
      block_13:ticks all 2000 late() {
          ;
      }

