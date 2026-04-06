! ----------------------------------------------------------------------------------- !
! The Research LINE source (R-LINE) model is in continuous development by various     !
! groups and is based on information from these groups: Federal Government employees, !
! contractors working within a United States Government contract, and non-Federal     !
! sources including research institutions.  These groups give the Government          !
! permission to use, prepare derivative works of, and distribute copies of their work !
! in the R-LINE model to the public and to permit others to do so.  The United States !
! Environmental Protection Agency therefore grants similar permission to use the      !
! R-LINE model, but users are requested to provide copies of derivative works or      !
! products designed to operate in the R-LINE model to the United States Government    !
! without restrictions as to use by others.  Software that is used with the R-LINE    !
! model but distributed under the GNU General Public License or the GNU Lesser        !
! General Public License is subject to their copyright restrictions.                  !
! ----------------------------------------------------------------------------------- !

      real*8 function Point_Conc(X,Y,Z)
! -----------------------------------------------------------------------------------
!     Written by AV, MGS and DKH
!     RLINE v1.2, November 2013
!
!     This function calculates the direct plume contribution 
!     of a point source using Gaussian dispersion. Then combines
!     the direct plume and meander contributions to determine
!     the total concentration from a point to the receptor.
!
! -----------------------------------------------------------------------------------
      use Line_Source_Data
      implicit none

! Debug flag (prints once per run)
      logical, save :: printed_once = .false.

! External functions:
      real(kind=double) :: Meander, expx
      real(kind=double) :: sigmay, sigmaz
      
! Local variables:
      real(kind=double) :: X,Y,Z ! inputs
      real(kind=double) :: Conc_m, Conc_p
      real(kind=double) :: sy, sz
      real(kind=double) :: fran
      real(kind=double) :: vert, horz,xd,yd 
      real(kind=double) :: heff
      real(kind=double) :: Hmix, Uuse, expo, depfac

! -----------------------------------------------------------------------------------
! ----Initialize point and meander concentrations
      Conc_p = 0.0
      Conc_m = 0.0
      fran   = 0.0
      sy     = 0.0
      xd     = Xr_rot-X
      heff   = Z  
        
      call Effective_Wind(xd,heff)
    
! ----Calculate direct plume concentration
      if (xd<0.0001) then     
        Conc_p = 0.0   
      else
        xd     = max(xd,xd_min)
        yd     = Yr_rot-Y
        sz     = sigmaz(xd) 
        sy     = sigmay(xd)
        vert   = sqrt(2.0/pi)*(expx(-0.5*((heff-Zrecep)/sz)**2)&
                 +expx(-0.5*((heff+Zrecep)/sz)**2))/(2.0*sz*ueff)
        horz   = 1/(sqrt(2.0*pi)*sy)*expx(-0.5*(yd/sy)**2)
        Conc_p = vert*horz 
      end if

! ----Calculate meander concentration
      fran   = 2.0*sigmav*sigmav/(ueff*ueff)    
      Conc_m = Meander(X,Y,Z)

! ----Combine direct plume and meander contributions
      if (op_C =='M') then
        Point_Conc = Conc_m*fran
      elseif(op_C =='P') then
        Point_Conc = Conc_p*(1-fran)
      else
        Point_Conc = Conc_p*(1-fran)+Conc_m*fran
      end if

! ----Optional dry deposition / settling depletion (first-order loss)
!     Depletion factor: exp(-(Vd * xd)/(Ueff * Hmix))
!     where Vd is group-specific deposition velocity (m/s),
!     xd is downwind distance (m), Ueff is effective wind speed (m/s),
!     Hmix is mixing height proxy (m).
      if (op_dep .EQ. 'Y') then
        Hmix = max(zmixed, 1.0d0)
        Uuse = max(ueff,   0.1d0)

        if (Vd_current .GT. 0.0d0) then
          expo = - Vd_current * max(xd,0.0d0) / (Uuse * Hmix)
          if (expo .LT. -50.0d0) expo = -50.0d0
          depfac = exp(expo)
        else
          expo = 0.0d0
          depfac = 1.0d0
        end if

        if (.not. printed_once) then
          write(*,*) 'DEBUG dep: op_dep=', op_dep
          write(*,*) 'DEBUG dep: Vd_current=', Vd_current
          write(*,*) 'DEBUG dep: xd=', xd, ' ueff=', ueff, ' zmixed=', zmixed
          write(*,*) 'DEBUG dep: expo=', expo, ' depfac=', depfac
          printed_once = .true.
        end if

        if (Vd_current .GT. 0.0d0) Point_Conc = Point_Conc * depfac
      end if

      end function
      
