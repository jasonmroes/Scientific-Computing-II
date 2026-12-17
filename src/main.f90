PROGRAM main
    USE iso_fortran_env, ONLY : REAL64, INT32
    USE input_output, ONLY : m, x, v, dt, n_steps, t_end, num_objects, save_interval, print_interval, load_data, store_x, print_status, MAX_STRING_LEN
    USE velocity_verlet, ONLY : new_position, acceleration, new_velocity

    IMPLICIT NONE

    INTEGER, PARAMETER :: ik=INT32
    INTEGER, PARAMETER :: rk=REAL64
    INTEGER :: step, i, n_saved
    REAL(REAL64), ALLOCATABLE :: a(:, :), a_new(:, :)
    CHARACTER(LEN=1024) :: save_file_path

    !  m, x, v, dt, n_steps, t_end


   CALL load_data()

    ! Initialise output
    write(6,  '(a)', advance="no") "Relative path to output file, default is run/output.csv (!will append to the file if it already exists!): "

    read (*, '(a)') save_file_path !(a), read the whole line as one string

    if (len_trim(save_file_path) == 0) save_file_path = "run/output.csv"


    ! check that the matrices were all allocated and thus useable
    IF (.NOT. allocated(m) .OR. .NOT. allocated(x) .OR. .NOT. allocated(v)) THEN
        WRITE(*, *) 'Failed to load configuration data; m, x, and/or v not allocated'
        RETURN
    END IF

    ! initialise gravity at time 0
    ALLOCATE(a(num_objects, 3), a_new(num_objects, 3))
    DO i = 1, num_objects
        a(i, :) = acceleration(x, m, i)
    END DO

    ! Initialise output to file and terminal
    call store_x(x, save_file_path)
    n_saved = 1
    call print_status(0_ik, print_interval, 0.0_rk, n_saved, x)    ! start report

    ! ------Main simulation loop --------
    ! determine new positions, then new accelerations, then new velocities
    DO step = 1, n_steps
        ! ----- velocity verlet -----
        x = new_position(x, v, a, dt)
        DO i = 1, num_objects
            a_new(i, :) = acceleration(x, m, i)
        END DO
        v = new_velocity(v, a, a_new, dt)
        a = a_new

        ! ----- save to file -----
        if (mod(step, save_interval) == 0 .or. step == n_steps) then
            call store_x(x, save_file_path)
            n_saved = n_saved + 1
        end if

        ! ----- print to terminal -----
        call print_status(step, print_interval, real(step, rk) * dt, n_saved, x)
    END DO

    ! test code
    ! WRITE(*, *) 'dt = ', dt
    ! WRITE(*, *) 't_end = ', t_end
    ! WRITE(*, *) 'n_steps = ', n_steps
    ! WRITE(*, *) 'm = ', m
    ! WRITE(*, *) 'x ='
    ! DO i = 1, SIZE(x, 1)
    !     WRITE(*, *) x(i, :)
    ! END DO
    ! WRITE(*, *) 'v ='
    ! DO i = 1, SIZE(v, 1)
    !     WRITE(*, *) v(i, :)
    ! END DO


    ! write(*, *) "testing total_gravity on 1"
    ! write(*, *) total_gravity(x, m, 1)

    ! write(*, *) "testing new position (0, 1, 0) velocity x=1, no gravity"
    ! WRITE(*,*) new_position(x(1, :), v(1, :), real(0.0, 8), dt)


END PROGRAM main
