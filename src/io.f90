MODULE input_output

USE iso_fortran_env, ONLY : int32, real64

IMPLICIT NONE

PRIVATE
PUBLIC :: m, x, v, num_objects, dt, n_steps, t_end, save_interval, print_interval, load_data, store_x, print_status, MAX_STRING_LEN


INTEGER, PARAMETER :: ik=int32
INTEGER, PARAMETER :: rk=real64
INTEGER :: MAX_STRING_LEN = 1024

INTEGER(ik)  ::  num_objects, n_steps, save_interval = 1, print_interval = 1
REAL(rk) :: dt=0.0, t_end=0.0

! N is unknown before input subroutine
REAL(rk), ALLOCATABLE :: m(:) ! array of size N
REAL(rk), ALLOCATABLE, DIMENSION(:, :) :: x, v ! array of size N, 3

CONTAINS
    SUBROUTINE load_data()
        INTEGER :: ios
        INTEGER :: i, j

        CHARACTER(len=MAX_STRING_LEN) :: fn
        CHARACTER(len=MAX_STRING_LEN) :: line, key, values
        CHARACTER(len=MAX_STRING_LEN) :: x_str, v_str, m_str


        write(6,'(a)',advance='no') 'Relative path to configuration file, default "run/test_config.csv": '
        read (*, '(a)') fn !(a), read the whole line as one string
        if (len_trim(fn) == 0) fn = "run/test_config.csv"

        x_str = ''
        v_str = ''
        m_str = ''

        ! open file and read all the lines
        open(unit=1, file=fn, iostat=ios, action='read', status='old')
        IF (ios /= 0) THEN
            write(*, *) "Error opening data file"
            return
        END IF

        DO
            read(1, '(A)', iostat=ios) line
            IF (ios < 0) exit ! Exit at the end of the file
            IF (ios /= 0) THEN  ! exit on any other read error
                write(*, *) "Error reading data file"
                close(1)
                return
            END IF

            IF (len_trim(line) == 0) CYCLE ! ignore empty lines

            ! Extract the key and associated values from a line
            CALL key_value(line, key, values, ios)
            IF (ios /= 0) THEN
                write(*, *) "Error: expected a key followed by comma-separated values"
                close(1)
                return
            END IF

            SELECT CASE (key)

                !-----integer variables------
                CASE ('dt')
                    read(values, *, iostat=ios) dt
                CASE ('num_steps')
                    read(values, *, iostat=ios) n_steps
                CASE ('t_end')
                    read(values, *, iostat=ios) t_end
                CASE ('num_objects')
                    read(values, *, iostat=ios) num_objects
                CASE ('save_interval')
                    read(values, *, iostat=ios) save_interval
                CASE ('print_interval')
                    read(values, *, iostat=ios) print_interval

                !-----arrays, size is still unknown-----
                !store first, allocate appropriate size array later
                CASE('x')
                    x_str = values
                CASE('v')
                    v_str = values
                CASE('m')
                    m_str = values
                !-----unknown key------
                CASE DEFAULT
                    write(*, *) "Error, unknown key: ", key
                    close(1)
                    return
            END SELECT

            IF (ios /= 0) THEN
                write(*, *) "Error: invalid values for key: ", key
                close(1)
                return
            END IF
        END DO
        close(1)

        !If these values are not strictly positive, a simulation would fail by definition
        IF (num_objects <= 0) THEN
            write(*, *) "Error: Invalid number of objects", num_objects
            return
        END IF

        IF (print_interval <= 0) THEN
            write(*, *) "Error: Non-positive print interval:", print_interval
            return
        END IF

        IF (save_interval <= 0) THEN
            write(*, *) "Error: Non-positive save interval:", save_interval
            return
        END IF

        ! If at least 2 of t_end, dt, n_steps are not defined, raise an error and abort
        ! TODO: Multiline expression for neatness
        IF((t_end <= 0.0 .and. dt <= 0.0) .or. (t_end <= 0.0 .and. n_steps <= 0.0) .or. (dt <= 0.0 .and. n_steps <= 0.0)) THEN
            
            write(*,*) "Error. Define at least two of t_end, dt and n_steps to strictly positive values."
            return 
        END IF

        IF (t_end == 0.0) THEN
            t_end = dt * n_steps
        
        ! total steps rounded UP to nearest integer
        ELSE IF (n_steps == 0) THEN
            n_steps = ceiling(t_end / dt)
            

        ELSE IF (dt == 0.0) THEN
            dt = t_end / n_steps
        END IF

        ! Verify that defined num_objects and the sizes of m, x and v agree
        if (num_objects /= value_counter(m_str)) then
            write(*, *) "Error: invalid amount of values for: m"
            return
        else if (num_objects /= value_counter(x_str)/3) then
            write(*, *) "Error: invalid amount of values for: x"
            return
        else if (num_objects /= value_counter(v_str)/3) then
            write(*, *) "Error: invalid amount of values for: v"
            return
        end if

        ! Allocate and define appropriately sized arrays
        allocate(m(num_objects))
        allocate(x(num_objects, 3))
        allocate(v(num_objects, 3))

        ! Read the values into the arrays. x, v are row vectors
        read(m_str, *, iostat=ios) m
        IF (ios /= 0) THEN
            write(*, *) "Error: invalid or missing values for key: m"
            return
        END IF
        read(x_str, *, iostat=ios) ((x(i, j), j=1,3), i=1,num_objects)
        IF (ios /= 0) THEN
            write(*, *) "Error: invalid or missing values for key: x"
            return
        END IF
        read(v_str, *, iostat=ios) ((v(i, j), j=1,3), i=1,num_objects)
        IF (ios /= 0) THEN
            write(*, *) "Error: invalid or missing values for key: v"
            return
        END IF

    END SUBROUTINE load_data

    subroutine store_x(x, save_file_path)
        ! Create structured output printed to a filepath
        ! TODO remove optionals
        REAL(rk), INTENT(IN) :: x(:, :)
        integer :: ios, unit_number=2, i
        CHARACTER(len=MAX_STRING_LEN) :: save_file_path

        ! Create new file if it does not yet exist.
        ! If file already exists, appends to it. Will continue to add to an "old" run!!
        open(unit=unit_number, file=save_file_path, iostat=ios, action='write', status='unknown', position='append')

        if (ios /= 0) then
            write(*, *) "Error creating output file."
            return
        end if

        call store_array_to_csv_line(x, 'x', unit_number)

        close(unit_number)

        end subroutine store_x

        subroutine print_status(step, step_size, time, n_saved, x)
            ! Print progress at start, end and every step-th increment
            integer(ik), intent(in) :: step, step_size    ! current increment, printing every step-size-th increment
            real(rk), intent(in) :: time       ! current simulation time
            integer(ik), intent(in) :: n_saved ! number of increments written to the output file so far
            real(rk), intent(in) :: x(:, :)    ! current positions, size (num_objects, 3)
            integer :: i

            if (step /= 0 .AND. step /= n_steps) then
                if (step_size <= 0) return
                if (mod(step, step_size) /= 0) return ! skip 'not at the right time'
            end if

            write(*, '(A)') repeat('-', 32)
            if (step == 0) then
                write(*, '(A)') 'Simulation start'
            else if (step == n_steps) THEN
                WRITE(*, '(A)') 'Simulation end'
            end if
            write(*, '(A,I0)') 'Number of objects:      ', size(x, 1) ! integer
            WRITE(*, '(A,I0,A,I0)') 'Step:                   ', step, ' of ', n_steps !string, integer, string, integer
            WRITE(*, '(A,ES12.5,A,ES12.5,A)') 'Time:                   ', time, ' of ', t_end, ' s' !string, some real, string, some real
            WRITE(*, '(A,I0)') 'Steps written to file:  ', n_saved !string, integer
            WRITE(*, '(A)') 'Positions:'
            DO i = 1, SIZE(x, 1)
                WRITE(*, '(A,I0,A,3ES15.6)') '  object ', i, ': ', x(i, :) !string, integer, string, array row
            END DO
        end subroutine print_status

    ! ------------ helpers ----------------

    SUBROUTINE key_value(line, key, values, ios)
        ! from a given line (string), split into the key and value parts

        CHARACTER(len=MAX_STRING_LEN), INTENT(in) :: line
        CHARACTER(len=MAX_STRING_LEN), INTENT(out) :: key, values
        INTEGER, INTENT(out) :: ios
        INTEGER :: comma_index

        comma_index = index(line, ",")
        IF (comma_index <= 1) THEN ! invalid comma placement or no comma present
            ios = 1
            return
        END IF

        key = trim(adjustl(line(:comma_index-1)))
        values = trim(adjustl(line(comma_index+1:)))
        ios = 0
    END SUBROUTINE

    INTEGER FUNCTION value_counter(line)
    ! count the amount of commas and thus values in a given string
        CHARACTER(len=MAX_STRING_LEN), INTENT(IN) :: line
        INTEGER :: i

        value_counter = 0

        do i = 1, len(line)
            if (line(i:i) == ',') then
                value_counter = value_counter + 1
            end if
        end do

        ! there is one fewer comma than there are values, so long as the string is not empty or empty spaces
        if (len(trim(line)) /= 0) then
            value_counter = value_counter + 1
        end if

        return
    END FUNCTION value_counter

    SUBROUTINE store_array_to_csv_line(array, var_name, output_unit)

    REAL(rk), INTENT(IN) :: array(:,:)
    CHARACTER(*) :: var_name !len=MAX_STRING_LEN leads to error 'actual string length is shorter ....
    INTEGER, INTENT(IN) :: output_unit

    INTEGER :: rows, cols, i, j

    rows = SIZE(array, 1)
    cols = SIZE(array, 2)

    ! Write variable name. Advance no to stay on the same line
    WRITE(output_unit, '(A)', ADVANCE='NO') TRIM(var_name)

    ! Write array elements
    DO i = 1, rows
        DO j = 1, cols
            WRITE(output_unit, '(",", ES24.16E3)', ADVANCE='NO') array(i,j) !write a comma, then the value with high precision.
        END DO
    END DO

    ! Advance write statement. Otherwise leads to NULL bytes and breaks everything :(
    WRITE(output_unit, *)

END SUBROUTINE store_array_to_csv_line
END MODULE
