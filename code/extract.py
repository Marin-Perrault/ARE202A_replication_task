# Optional provenance step; requires pandas and original ERCOT_Final.dta.
import pandas as pd
from pathlib import Path
import sys
variables = 'tot_d_elec wind segmented hour month year dow monthyear tot_load fuelratio TempCelsius spp_wind spp_load load_h load_n load_s load_w'.split()
d = pd.read_stata(sys.argv[1], columns=variables, convert_categoricals=False, convert_dates=False)
Path('data').mkdir(exist_ok=True)
d.astype('float64').to_csv('data/ercot.csv', index=False)
