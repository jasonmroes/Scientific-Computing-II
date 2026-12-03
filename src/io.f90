module input_output

use iso_fortran_env, only : int32, real64

implicit none

private
public :: mass_objects, x, v, dt, t_end, n_steps


integer, parameter :: ik=int32
integer, parameter :: rk=real64

integer(ik), intent(in)  ::  num_objects, n_steps
real(rk), intent(in) :: dt=0.0, t_end=0.0

! N is unknown before input subroutine
real(rk), allocatable :: mass_objects(:) ! array of size N:1
real(rk), allocatable, dimension(:, :) :: x, v ! array of size N:3

contains
    subroutine load_data(fn)
    character(len=20) :: fn


    if not present(fn) then
        fn = "config.csv"
        end if

    ! open file and read all the variables. If one variable is missing, report this and exit
    end subroutine load_data
end module
