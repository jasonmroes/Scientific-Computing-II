PROGRAM main
    USE input_output
    IMPLICIT NONE

    CHARACTER(len=256) :: config_file = 'config.csv'
    INTEGER :: i

    CALL load_data(config_file)

    IF (.NOT. allocated(m) .OR. .NOT. allocated(x) .OR. .NOT. allocated(v)) THEN
        ERROR STOP 'Failed to load configuration data'
    END IF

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
END PROGRAM main
