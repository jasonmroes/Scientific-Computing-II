program test
implicit none
CHARACTER(len=256) :: line, var_name
CHARACTER(len=256) :: key, values
INTEGER :: comma_index, ios

REAL, ALLOCATABLE, DIMENSION(:) :: blah, i

line = "blah, 5000, 2000           "

print *, trim(line)

! find the index of the comma
comma_index = index(line, ",")
!print *, comma_index
! PRINT *, line(1:comma_index-1)
! key is the part to the left of the first comma. After is one or more blahues
key = trim(line(:comma_index-1))
values = trim(line(comma_index+1:))





! extract each blahue in the 'blahues section' and translate it into an array
comma_index = index(values, ",")

! turn the remaining 'values' part of the string to numbers, assign it to the variable
read(values, *, iostat=ios) blah

print *, i

end program test
