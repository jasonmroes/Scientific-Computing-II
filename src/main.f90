MODULE velocity_verlet
! Functions for updating positions and velocities

CONTAINS

    REAL ELEMENTAL SUBROUTINE new_position(x, v, a):
    ! elemental: determine per object, per direction component
    ! x_i+1 = x_i + v_i * dt + 0.5 * a_i * dt**2

    REAL :: x, v, a
    REAL :: new_position

    END SUBROUTINE new_position



END MODULE velocity_verlet

PROGRAM main
    USE input_output, ONLY : m, x, v, dt, n_steps, t_end, load_data
    IMPLICIT NONE

    CHARACTER(len=256) :: config_file = 'config.csv'
    INTEGER :: i

    !  m, x, v, dt, n_steps, t_end
    ! TODO prompt for config file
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
