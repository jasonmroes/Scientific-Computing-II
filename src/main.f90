MODULE velocity_verlet
! Functions for updating positions and velocities
USE iso_fortran_env, ONLY : int32, REAL64
IMPLICIT NONE

PRIVATE
PUBLIC :: total_gravity, new_position, acceleration

CONTAINS

    FUNCTION total_gravity(x, m, main_index) RESULT(gravity)
    ! Sum the gravitational force on one object from all other objects.
    REAL(REAL64), INTENT(IN) :: x(:, :), m(:)
    INTEGER(INT32), INTENT(IN) :: main_index
    REAL(REAL64) :: gravity(SIZE(x, 2))
    REAL(REAL64) :: displacement(SIZE(x, 2)), distance_squared
    REAL(REAL64), PARAMETER :: G = 6.67430E-11_REAL64
    INTEGER(INT32) :: i

    gravity = real(0.0, real64)
    DO i = 1, SIZE(m)
        IF (i == main_index) CYCLE

        displacement = x(i, :) - x(main_index, :)
        distance_squared = SUM(displacement ** 2)
        gravity = gravity + G * m(main_index) * m(i) * displacement / distance_squared ** 1.5_REAL64
    END DO
    END FUNCTION total_gravity

    ELEMENTAL REAL(REAL64) FUNCTION new_position(x, v, a, dt)
    ! elemental: determine per object, per direction component
    ! x_i+1 = x_i + v_i * dt + 0.5 * a_i * dt**2
    REAL(REAL64), intent(in) :: x, v, a, dt
    new_position = x + v * dt + 0.5 * a * dt ** 2
    return
    END FUNCTION new_position


    FUNCTION acceleration(x, m, main_index) RESULT(accel)
    ! Determine acceleration due to gravity per direction.
    REAL(REAL64), INTENT(IN) :: x(:, :), m(:)
    INTEGER(INT32), INTENT(IN) :: main_index
    REAL(REAL64) :: accel(SIZE(x, 2))

    accel = total_gravity(x, m, main_index) / m(main_index)
    END FUNCTION acceleration

END MODULE velocity_verlet



PROGRAM main
    USE input_output, ONLY : m, x, v, dt, n_steps, t_end, load_data, num_objects
    USE velocity_verlet, ONLY : new_position, total_gravity, acceleration

    IMPLICIT NONE

    CHARACTER(len=256) :: config_file
    REAL(REAL64):: t

    !  m, x, v, dt, n_steps, t_end

    write(6,'(a)',advance='no') 'Relative path to configuration file, default "run/config.csv": '
    read (*, '(a)') config_file !(a), read the whole line as one string
    if (len_trim(config_file) == 0) config_file = "run/test_config.csv"

   CALL load_data(config_file)

    ! check that the matrices were all allocated and thus useable
    IF (.NOT. allocated(m) .OR. .NOT. allocated(x) .OR. .NOT. allocated(v)) THEN
        WRITE(*, *) 'Failed to load configuration data; m, x, and/or v not allocated'
        RETURN
    END IF

    DO  t=0,  

    !Test print code
    WRITE(*, *) 'dt = ', dt
    WRITE(*, *) 't_end = ', t_end
    WRITE(*, *) 'n_steps = ', n_steps
    WRITE(*, *) 'm = ', m
    WRITE(*, *) 'x ='
    DO i = 1, SIZE(x, 1)
        WRITE(*, *) x(i, :)
    END DO
    WRITE(*, *) 'v ='
    DO i = 1, SIZE(v, 1)
        WRITE(*, *) v(i, :)
    END DO


    write(*, *) "testing total_gravity on 1"
    write(*, *) total_gravity(x, m, 1)

    write(*, *) "testing new position (0, 1, 0) velocity x=1, no gravity"
    WRITE(*,*) new_position(x(1, :), v(1, :), real(0.0, 8), dt)


END PROGRAM main
