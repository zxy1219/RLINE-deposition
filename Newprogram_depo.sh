#!/usr/bin/env bash
set -euo pipefail

# ----------------------------------------
# R-LINE build script (with deposition)
# Produces: Newprogram_depo.out
# ----------------------------------------

FC=${FC:-gfortran}

# You can tune these for production once validated:
# -O2 for speed, remove -fbounds-check for performance
FFLAGS="-Wall -O1 -fbounds-check"
LDFLAGS=""

echo "Using Fortran compiler: ${FC}"
echo "FFLAGS: ${FFLAGS}"

# Clean old build products
rm -f ./*.o ./*.mod Newprogram_depo.out

# -------------------------
# Compile (order matters for modules)
# -------------------------
${FC} -c ${FFLAGS} Data_Structures.f90
${FC} -c ${FFLAGS} Line_Source_Data.f90
${FC} -c ${FFLAGS} RLINE_Main.f90

${FC} -c ${FFLAGS} Read_Line_Source_Inputs_depo.f90
${FC} -c ${FFLAGS} Read_Met_Inputs.f90
${FC} -c ${FFLAGS} Read_Receptors.f90
${FC} -c ${FFLAGS} Read_Sources.f90

# NEW (deposition-enabled build): make sure this exists in your source folder
${FC} -c ${FFLAGS} Read_Deposition_Groups.f90

${FC} -c ${FFLAGS} Compute_File_Size.f90
${FC} -c ${FFLAGS} Create_Exp_Table.f90
${FC} -c ${FFLAGS} Expx.f90

${FC} -c ${FFLAGS} Fill_Met.f90
${FC} -c ${FFLAGS} Compute_Met.f90
${FC} -c ${FFLAGS} Translate_Rotate.f90
${FC} -c ${FFLAGS} Numerical_Line_Source.f90
${FC} -c ${FFLAGS} Point_Conc_depo.f90
${FC} -c ${FFLAGS} Meander.f90
${FC} -c ${FFLAGS} Polyinterp.f90
${FC} -c ${FFLAGS} Sigmay.f90
${FC} -c ${FFLAGS} Sigmaz.f90
${FC} -c ${FFLAGS} MOST_Wind.f90
${FC} -c ${FFLAGS} Effective_Wind.f90

${FC} -c ${FFLAGS} Analytical_Line_Source.f90
${FC} -c ${FFLAGS} Analytical_Line_Parallel.f90

${FC} -c ${FFLAGS} Barrier_Displacement.f90
${FC} -c ${FFLAGS} Depressed_Displacement.f90

${FC} -c ${FFLAGS} Write_Hourly_All.f90
${FC} -c ${FFLAGS} Write_Hourly_by_Month.f90
${FC} -c ${FFLAGS} Write_Daily_Ave.f90
${FC} -c ${FFLAGS} Deallocate_arrays.f90

# -------------------------
# Link
# -------------------------
${FC} ${LDFLAGS} -o Newprogram_depo.out \
  Fill_Met.o Translate_Rotate.o Compute_File_Size.o Sigmay.o \
  Line_Source_Data.o RLINE_Main.o Meander.o Compute_Met.o \
  Numerical_Line_Source.o Analytical_Line_Source.o \
  Analytical_Line_Parallel.o Point_Conc_depo.o Polyinterp.o \
  Read_Line_Source_Inputs_depo.o Read_Met_Inputs.o Read_Receptors.o \
  Read_Sources.o Read_Deposition_Groups.o \
  Data_Structures.o Sigmaz.o Write_Hourly_All.o \
  Write_Daily_Ave.o Write_Hourly_by_Month.o MOST_Wind.o \
  Effective_Wind.o Create_Exp_Table.o Expx.o Barrier_Displacement.o \
  Depressed_Displacement.o Deallocate_arrays.o

echo "Build complete: ./Newprogram_depo.out"
