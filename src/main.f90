MODULE velocity_verlet
! Functions for updating positions and velocities
USE iso_fortran_env, ONLY : int32, REAL64
IMPLICIT NONE

CONTAINS

    REAL(real64) FUNCTION f_g(x1, x2, m1, m2)
    ! determine gravity between two objects
    REAL(REAL64), intent(IN), dimension(3) :: x1, x2
    REAL(REAL64), intent(IN) :: m1, m2
    REAL(REAL64)  :: G=6.67430e-11, r_squared
    INTEGER(int32) :: num_objects

    ! distance between two objects
    r_squared = (x1(1) - x2(1))**2  + (x1(2) - x2(2))**2 + (x1(3) - x2(3)**2)

    f_g = G * (m1 * m2 / r_squared)
    END FUNCTION F_g


    ELEMENTAL REAL FUNCTION new_position(x, v, a, dt)
    ! elemental: determine per object, per direction component
    ! x_i+1 = x_i + v_i * dt + 0.5 * a_i * dt**2
    REAL(REAL64), intent(in) :: x, v, a, dt
    new_position = x + v * dt + 0.5 * a * dt ** 2
    return
    END FUNCTION new_position





END MODULE velocity_verlet



PROGRAM main
    USE input_output, ONLY : m, x, v, dt, n_steps, t_end, load_data, num_objects
    USE velocity_verlet, ONLY : new_position, f_g

    IMPLICIT NONE

    CHARACTER(len=256) :: config_file
    INTEGER :: i

    !  m, x, v, dt, n_steps, t_end

    write(6,'(a)',advance='no') 'Relative path to configuration file, default "run/config.csv": '
    read (*, '(a)') config_file !(a), read the whole line as one string
    if (len_trim(config_file) == 0) config_file = "run/test_config.csv"

   CALL load_data(config_file)

    ! check that the matrices were all allocated and thus useable
    IF (.NOT. allocated(m) .OR. .NOT. allocated(x) .OR. .NOT. allocated(v)) THEN
        WRITE(*, *) 'Failed to load configuration data'
        RETURN
    END IF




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

    write(*, *) "testing F_g between 1 and 2"
    write(*, *) F_g(x(1, :), x(2, :), m(1), m(2))

    write(*, *) "testing new position (0, 1, 0) velocity x=1, no gravity"
    WRITE(*,*) new_position(x(1, :), v(1, :), real(0.0, 8), dt)


END PROGRAM main
