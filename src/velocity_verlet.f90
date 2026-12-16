MODULE velocity_verlet
! Functions for updating positions and velocities
USE iso_fortran_env, ONLY : int32, REAL64
IMPLICIT NONE

PRIVATE
PUBLIC :: total_gravity, new_position, acceleration, new_velocity

CONTAINS

    FUNCTION total_gravity(x, m, main_index) RESULT(gravity)
    ! Sum the gravitational force on one object from all other objects.
    ! This implementation does recalculate every F_g on every object rather than storing and inverting mutual attraction
    ! This wastes computations but it is somewhat simpler to implement

    REAL(REAL64), INTENT(IN) :: x(:, :), m(:) !position of all objects, size(num_objects, 3) and masses, size(num_objects)
    INTEGER(INT32), INTENT(IN) :: main_index ! Which object
    REAL(REAL64) :: gravity(SIZE(x, 2)) ! Total gravitational force on the main object per direction
    REAL(REAL64) :: displacement(SIZE(x, 2)), distance_squared ! Distance per dimension and distance total squared
    REAL(REAL64), PARAMETER :: G = 6.67430E-11_REAL64
    INTEGER(INT32) :: i

    gravity = real(0.0, real64)
    DO i = 1, SIZE(m)
        IF (i == main_index) CYCLE ! objects don't attract themselves in a direction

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
    ! Determine on object main_index acceleration due to gravity per direction.
    REAL(REAL64), INTENT(IN) :: x(:, :), m(:)
    INTEGER(INT32), INTENT(IN) :: main_index
    REAL(REAL64) :: accel(SIZE(x, 2))

    accel = total_gravity(x, m, main_index) / m(main_index)
    return
    END FUNCTION acceleration

    FUNCTION new_velocity(v, a_old, a_new, dt) RESULT(v_new)
    ! Update each object's velocity using the old and new accelerations.
    REAL(REAL64), INTENT(IN) :: v(:, :), a_old(:, :), a_new(:, :)
    REAL(REAL64), INTENT(IN) :: dt
    REAL(REAL64) :: v_new(SIZE(v, 1), 3)

    v_new = v + 0.5_REAL64 * (a_old + a_new) * dt
    return
    END FUNCTION new_velocity

END MODULE velocity_verlet
