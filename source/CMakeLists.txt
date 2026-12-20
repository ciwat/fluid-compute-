set_property(DIRECTORY PROPERTY max::external YES)
set_property(DIRECTORY PROPERTY max::glob ON)
project(fluid.compute)

target_compile_features(fluid.compute PRIVATE cxx_std_17)
