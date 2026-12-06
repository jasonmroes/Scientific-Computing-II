MODULE velocity_verlet
! Functions for updating positions and velocities
USE iso_fortran_env, ONLY : int32, REAL64

CONTAINS

    ELEMENTAL REAL FUNCTION F_g(x, m, num_objects)
    ! determine gravity between each object
    REAL(REAL64), intent(IN) :: x, m
    INTEGER(int32), intent(in) :: num_objects

    END FUNCTION F_g

    ELEMENTAL REAL FUNCTION new_position(x, v, a)
    ! elemental: determine per object, per direction component
    ! x_i+1 = x_i + v_i * dt + 0.5 * a_i * dt**2

    REAL(REAL64), intent(in) :: x, v, a
    new_position = x + v * dt + 0.5 * a_i * dt ** 2
    return
    END FUNCTION new_position

END MODULE velocity_verlet

PROGRAM main
    USE input_output, ONLY : m, x, v, dt, n_steps, t_end, load_data, num_objects
    USE velocity_verlet, ONLY : new_position
    IMPLICIT NONE

    CHARACTER(len=256) :: config_file
    INTEGER :: i

    !  m, x, v, dt, n_steps, t_end

    write(6,'(a)',advance='no') 'Relative path to configuration file, default "src/config.csv": '
    read *, config_file

    CALL load_data(config_file)

    ! check that the matrices were all allocated and thus useable
    IF (.NOT. allocated(m) .OR. .NOT. allocated(x) .OR. .NOT. allocated(v)) THEN
        WRITE(*, *) 'Failed to load configuration data'
        RETURN
    END IF
!     Test print code
!     WRITE(*, *) 'dt = ', dt
!     WRITE(*, *) 't_end = ', t_end
!     WRITE(*, *) 'n_steps = ', n_steps
!     WRITE(*, *) 'm = ', m
!     WRITE(*, *) 'x ='
!     DO i = 1, SIZE(x, 1)
!         WRITE(*, *) x(i, :)
!     END DO
!     WRITE(*, *) 'v ='
!     DO i = 1, SIZE(v, 1)
!         WRITE(*, *) v(i, :)
!     END DO


END PROGRAM main
