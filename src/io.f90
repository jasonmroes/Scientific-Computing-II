MODULE input_output

USE iso_fortran_env, ONLY : int32, REAL64

IMPLICIT NONE

PRIVATE
PUBLIC :: mass_objects, x, v, dt, t_end, n_steps


INTEGER, PARAMETER :: ik=int32
INTEGER, PARAMETER :: rk=REAL64

INTEGER(ik), INTENT(in)  ::  num_objects, n_steps
REAL(rk), INTENT(in) :: dt=0.0, t_end=0.0

! N is unknown before input subroutine
REAL(rk), ALLOCATABLE :: mass_objects(:) ! array of size N:1
REAL(rk), ALLOCATABLE, DIMENSION(:, :) :: x, v ! array of size N:3

CONTAINS
    SUBROUTINE load_data(fn)
    CHARACTER(len=20), optional :: fn
    INTEGER :: ios

    IF (present(fn)) THEN
        fn = "config.csv"
        END IF

    ! open file and read all the lines
    ! one line contains a variable name, and
    open(unit=1, filename=fn, iostat=ios, action='read', status='old')
        DO
            read(1, *, iostat=ios) line ! read a line
            IF (ios /= 0) exit ! end of file exit

            IF (len_trim(line) == 0) CYCLE ! ignore empty lines

            !

        END DO
    close(1)

    END SUBROUTINE load_data
END MODULE
