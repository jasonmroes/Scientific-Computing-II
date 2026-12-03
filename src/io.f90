MODULE input_output

USE iso_fortran_env, ONLY : int32, REAL64

IMPLICIT NONE

PRIVATE
PUBLIC :: mass_objects, x, v, dt, t_end, n_steps


INTEGER, PARAMETER :: ik=int32
INTEGER, PARAMETER :: rk=REAL64
INTEGER :: MAX_STRING_LEN = 256

INTEGER(ik), INTENT(in)  ::  num_objects, n_steps
REAL(rk), INTENT(in) :: dt=0.0, t_end=0.0

! N is unknown before input subroutine
REAL(rk), ALLOCATABLE :: mass_objects(:) ! array of size N
REAL(rk), ALLOCATABLE, DIMENSION(:, :) :: x, v ! array of size N:3

CONTAINS
    SUBROUTINE load_data(fn)
        CHARACTER(len=MAX_STRING_LEN), optional :: fn
        CHARACTER(len=MAX_STRING_LEN) :: key, values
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

                ! Extract the key and associated values from a line
                call key_value(line)


                select case key
                    !-----integer variables------
                    case ('dt')
                        read(line, *, iostat=ios) dt
                    case ('num_steps')
                        read(line, *, iostat=ios) n_steps
                    case ('t_end')
                        read(line, *, iostat=ios) t_end
                    case('num_objects')
                        read(line, *, iostat=ios) num_objects
                end select

            END DO
        close(1)

    END SUBROUTINE load_data

    ! ------------ helpers ----------------

    SUBROUTINE key_value(line)
        ! from a given line (string), split into the key and value parts

        CHARACTER(len=256) :: line, var_name
        CHARACTER(len=256) :: key, values
        INTEGER :: comma_index

        print *, trim(line)

        comma_index = index(line, ",")

        ! key is the part to the left of the first comma. After is one or more values
        key = trim(line(:comma_index-1))
        values = line(comma_index+1:)
    END SUBROUTINE

END MODULE
