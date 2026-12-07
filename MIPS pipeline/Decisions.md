
## Quartus project setup

- Updated the Quartus top-level assignment from the stale `MIPSpipeline` name to `MIPS`, added `MIPS_Pipeline/MIPS.v` as the source entry, and added its directory to the include search path. This makes the existing QPF/QSF project analyze the actual RTL.
- Quartus 18.1 analysis/elaboration passed with zero errors. Its memory initialization warnings reflect the 14-word instruction image and empty `memdata.dat`; simulation is still needed to check behavior.