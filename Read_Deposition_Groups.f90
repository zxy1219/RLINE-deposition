      subroutine Read_Deposition_Groups
! -----------------------------------------------------------------------------------
!     Optional extension for RLINE v1.2:
!     Read group-specific dry deposition velocity (Vd, m/s) and store in Vd_group.
!
!     Enhancement: if DepositionGroupName is provided (non-blank), the model will
!     look up Vd for that name in DepositionFileName and apply that Vd to ALL groups
!     (Vd_group(:)=Vd_override). This allows users to control the group used for
!     deposition lookup independently of source grouping.
!
!     File format (whitespace-delimited), one mapping per line:
!       <group_name>   <Vd_m_per_s>
!
!     Lines beginning with '!' or blank lines are ignored.
! -----------------------------------------------------------------------------------

      Use Line_Source_Data
      Implicit None

      Integer            :: ios, unit, i
      Logical            :: ex
      Character(len=200) :: line
      Character(len=40)  :: gname
      Real(kind=double)  :: vd
      Logical            :: found_override

! --- Initialize defaults
      if (.not. allocated(Vd_group)) then
        allocate(Vd_group(Number_Groups))
      end if
      Vd_group = 0.0d0
      Vd_current = 0.0d0
      Vd_override = 0.0d0

      if (op_dep .NE. 'Y') then
        return
      end if

      inquire(file=DepositionFileName, exist=ex)
      if (.not. ex) then
        write(*,*) "WARNING: deposition file not found: ", trim(DepositionFileName)
        write(*,*) "WARNING: proceeding with op_dep='N' (no deposition)."
        op_dep = 'N'
        return
      end if

      unit = 77
      open(unit=unit, file=DepositionFileName, status='old', action='read', iostat=ios)
      if (ios .NE. 0) then
        write(*,*) "WARNING: unable to open deposition file: ", trim(DepositionFileName)
        write(*,*) "WARNING: proceeding with op_dep='N' (no deposition)."
        op_dep = 'N'
        return
      end if

      found_override = .false.

      do
        read(unit,'(A)', iostat=ios) line
        if (ios .NE. 0) exit
        line = adjustl(line)
        if (trim(line) .EQ. '') cycle
        if (line(1:1) .EQ. '!') cycle

        gname = ''
        vd    = 0.0d0
        read(line,*, iostat=ios) gname, vd
        if (ios .NE. 0) cycle

        ! --- If user provided an explicit group name, capture its Vd
        if (len_trim(DepositionGroupName) .GT. 0) then
          if (trim(gname) .EQ. trim(DepositionGroupName)) then
            Vd_override = vd
            found_override = .true.
          end if
        end if

        ! --- Standard mapping by Group_Names
        do i = 1, Number_Groups
          if (trim(gname) .EQ. trim(Group_Names(i))) then
            Vd_group(i) = vd
          end if
        end do
      end do

      close(unit)

      ! --- Apply override if requested
      if (len_trim(DepositionGroupName) .GT. 0) then
        if (found_override) then
          Vd_group = Vd_override
        else
          write(*,*) "WARNING: DepositionGroupName not found in deposition file: ", trim(DepositionGroupName)
          write(*,*) "WARNING: proceeding with op_dep='N' (no deposition)."
          op_dep = 'N'
          Vd_group = 0.0d0
          Vd_current = 0.0d0
        end if
      end if

      end subroutine Read_Deposition_Groups
