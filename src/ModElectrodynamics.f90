! Copyright 2021, the GITM Development Team (see srcDoc/dev_team.md for members)
! Full license can be found in LICENSE

module ModElectrodynamics

  use ModSizeGitm
  use ModIE

  ! This is the divergence of the Neutral wind current
  real, dimension(-1:nLons + 2, -1:nLats + 2, 1:nAlts) :: DivJu

  ! This is the height integral of the divergence
  real, dimension(-1:nLons + 2, -1:nLats + 2) :: DivJuAlt

  ! This is the field-line integral of the conductance and divergence
  real, dimension(-1:nLons + 2, -1:nLats + 2) :: &
    HallFieldLine, PedersenFieldLine, DivJuFieldLine, LengthFieldLine

  ! This is the field-line integral of the conductance and divergence
  real, dimension(-1:nLons + 2, -1:nLats + 2) :: &
    SigmaPP, SigmaLL, SigmaHH, SigmaCC, SigmaPL, SigmaLP, &
    KDpm, KDlm, Kpm, Klm
  real, dimension(-1:nLons + 2, -1:nLats + 2, -1:nAlts + 2) :: ed1, ed2, je1, je2
  logical :: FloatNorth = .true.
  logical :: FloatSouth = .true.
  logical :: PinSinglePoint = .false.
  logical :: UseMeanConstraint = .true.
  logical :: CosTestSetup = .false.
  integer :: MetricTest = 0 ! 0,1,2,3
  logical :: FACsOn = .true.
  logical :: UseWindDynamo = .true.
  logical :: BalanceFACs = .true.
  ! TEST: FACs poleward of this |MLat| - zero (Weimer only)
  real :: FACCapCutoff = 90.0
  ! With the Weimer05 potential, take the FACs from EW-FAC (Edwards & Weimer)
  ! instead of Weimer05.
  logical :: UseEwFac = .true.
  ! Solver rows with |MLat| >= this are fixed to the Weimer potential;
  ! FAC + wind equations are solved only equatorward. Set to 90.0 to solve the whole grid.
  real :: FixedPotentialLat = 90.0
  ! UseDynamoPotentialOnly = .true.:no blending with the empirical model/Weimer at high latitudes.
  logical :: UseDynamoPotentialOnly = .true.

  ! This is the field aligned integral in magnetic coordinates
  real, dimension(:, :), allocatable :: DivJuFieldLineMC

  ! These are the conductances in magnetic coordinates
  real, dimension(:, :), allocatable :: SigmaHallMC
  real, dimension(:, :), allocatable :: SigmaPedersenMC

  real, dimension(:, :), allocatable :: SigmaPPMC
  real, dimension(:, :), allocatable :: SigmaLLMC
  real, dimension(:, :), allocatable :: SigmaHHMC
  real, dimension(:, :), allocatable :: SigmaCCMC
  real, dimension(:, :), allocatable :: SigmaPLMC
  real, dimension(:, :), allocatable :: SigmaLPMC
  real, dimension(:, :), allocatable :: AverageMC

  real, dimension(:, :), allocatable :: KDpmMC, kpmMC
  real, dimension(:, :), allocatable :: KDlmMC, klmMC
! New parameters
  real, dimension(:, :), allocatable :: SigmaCowlingMC
  real, dimension(:, :), allocatable :: dSigmaCowlingdpMC
  real, dimension(:, :), allocatable :: dSigmaLLdpMC
  real, dimension(:, :), allocatable :: dKDlmdpMC
  real, dimension(:, :), allocatable :: Ed1new
  real, dimension(:, :), allocatable :: Ed2new
!
  ! These are the magnetic coordinates
  real, dimension(:, :), allocatable :: MagLatMC
  real, dimension(:, :), allocatable :: MagLocTimeMC
  real, dimension(:, :), allocatable :: MagLonMC
  real, dimension(:, :), allocatable :: GeoLonMC
  real, dimension(:, :), allocatable :: GeoLatMC

  real, dimension(:, :), allocatable :: MagBufferMC
  real, dimension(:, :), allocatable :: LengthMC

  real, dimension(:, :), allocatable :: &
    solver_a_mc, solver_b_mc, solver_c_mc, solver_d_mc, solver_e_mc, &
    solver_s_mc, deltalmc, deltapmc, &
    dSigmaLLdlMC, dSigmaLPdlMC, dSigmaPLdpMC, dSigmaPPdpMC, &
    dKDpmdpMC, dKDlmdlMC, DynamoPotentialMC, &
    dKpmdpMC, dKlmdlMC, &
    solver_amc, solver_bmc, solver_cmc, solver_dmc, solver_emc, &
    solver_smc, DynamoPotential_MC

  real, dimension(:, :), allocatable :: oldpotmc

  real, dimension(:), allocatable :: &
    x, y, rhs, b, d_I, e_I, e1_I, f_I, f1_I, d_lu, e_lu, e1_lu, f_lu, f1_lu, e2_lu, f2_lu, c_I
  ! Coupling
  real, allocatable :: gamma_y(:, :)
  real :: gamma_peak = 100.0, gamma_min = 25.0 ! 100 and 25

  real, dimension(:, :), allocatable :: &
    FullPotentialMC, FACsMC, FAC_comp, wind_driven_comp

  integer :: nMagLats, nMagLons  ! Calculated automatically
  ! Set the resolution of the magnetic grid with these
  real :: MagLatRes = 0.5
  real :: MagLonRes = 4.0
  logical :: IsInitialized = .false.

  !----------------------------------------------------------------------
  ! These are in geographic coordinates :

  real, dimension(-1:nLons + 2, -1:nLats + 2, nBlocksMax) :: &
    HallConductance, PedersenConductance

  real, dimension(-1:nLons + 2, -1:nLats + 2, -1:nAlts + 2) :: &
    Sigma_0, Sigma_Pedersen, Sigma_Hall

  real, dimension(-1:nLons + 2, -1:nLats + 2, -1:nAlts + 2, 3) :: &
    UxB, Ju

  real :: SigmaR(-1:nLons + 2, -1:nLats + 2, -1:nAlts + 2, 3, 3)

  ! --------------------------------------------------------------------
  ! For ext/Electrodynamics
  ! --------------------------------------------------------------------

  logical :: didInitGetPotential = .false.
  type(ieModel), allocatable :: IEModel_

end module ModElectrodynamics
