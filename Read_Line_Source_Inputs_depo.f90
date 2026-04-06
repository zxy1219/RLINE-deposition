      subroutine Read_Line_Source_Inputs
! ------------------------------------------------------------------------------
!     Reads inputs from Line_Source_Inputs.txt (RLINE v1.2)
!     Robustly reads optional deposition settings at end of file:
!       op_dep, DepositionFileName, DepositionGroupName
!     Skips blank lines and lines beginning with '!', '-', '('.
! ------------------------------------------------------------------------------

      Use Line_Source_Data
      Implicit None

      Integer            :: ReadStatus
      Integer            :: ios
      Character(len=80)  :: token

      Open(Unit=10, File="Line_Source_Inputs.txt", Status="Old", Action="Read", Iostat=ReadStatus)
      if (ReadStatus .NE. 0) then
        write(*,*) "ERROR: Cannot open Line_Source_Inputs.txt"
        stop
      end if

! ---- Input files
      Read(10,*)
      Read(10,*)
      Read(10,*)SourceFileName
      Read(10,*)

      Read(10,*)
      Read(10,*)
      Read(10,*)ReceptorFileName

      Read(10,*)
      Read(10,*)
      Read(10,*)InputSurfaceFile

      Read(10,*)
      Read(10,*)
      Read(10,*)OutputReceptorFile

! ---- User specified run options
      Read(10,*)
      Read(10,*)
      Read(10,*)Error_Limit

      Read(10,*)
      Read(10,*)
      Read(10,*)fac_dispht

! ---- Output options
      Read(10,*)
      Read(10,*)
      Read(10,*)
      Read(10,*)
      Read(10,*)op_C

      Read(10,*)
      Read(10,*)
      Read(10,*)op_ave

      Read(10,*)
      Read(10,*)
      Read(10,*)op_monthly

      Read(10,*)
      Read(10,*)
      Read(10,*)op_warn

! ---- BETA OPTIONS
      Read(10,*)
      Read(10,*)
      Read(10,*)
      Read(10,*)
      Read(10,*)op_Analytical

      Read(10,*)
      Read(10,*)
      Read(10,*)op_SC

      Read(10,*)
      Read(10,*)
      Read(10,*)op_width, width

! ---- Optional deposition options (backwards compatible)
      op_dep = 'N'
      DepositionFileName = 'Deposition_Group.txt'
      DepositionGroupName = ''
      Vd_override = 0.0d0

      call NextToken(10, token, ios)
      if (ios .EQ. 0) then
        if (token(1:1) .EQ. 'Y' .OR. token(1:1) .EQ. 'N') then
          op_dep = token(1:1)
        else
          op_dep = 'N'
        end if
      end if

      if (op_dep .EQ. 'Y') then
        call NextToken(10, token, ios)
        if (ios .EQ. 0 .AND. len_trim(token) .GT. 0) then
          DepositionFileName = trim(token)
        end if

        call NextToken(10, token, ios)
        if (ios .EQ. 0 .AND. len_trim(token) .GT. 0) then
          DepositionGroupName = trim(token)
        end if
      end if

      Close(Unit=10)

      width = abs(width)

      if (op_monthly =='M')then
      else if (op_monthly =='A')then
      else
        write(*,*) "WARNING: User has selected NO hourly output files! "
      end if

      if (op_ave =='Y')then
      else
        write(*,*) "WARNING: User has selected NO daily average output file! "
      end if

      return

contains

      subroutine NextToken(u, outtok, status)
        integer, intent(in) :: u
        character(len=*), intent(out) :: outtok
        integer, intent(out) :: status
        character(len=256) :: l
        integer :: is

        outtok = ''
        status = 1

        do
          read(u,'(A)', iostat=is) l
          if (is .NE. 0) then
            status = is
            exit
          end if

          l = adjustl(l)
          if (len_trim(l) .EQ. 0) cycle
          if (l(1:1) .EQ. '!') cycle
          if (l(1:1) .EQ. '-') cycle
          if (l(1:1) .EQ. '(') cycle

          read(l,*, iostat=is) outtok
          if (is .NE. 0) cycle

          outtok = adjustl(outtok)
          status = 0
          exit
        end do
      end subroutine NextToken

      End Subroutine Read_Line_Source_Inputs
