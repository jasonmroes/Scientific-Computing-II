program test
implicit none
CHARACTER(len=256) :: line, var_name
CHARACTER(len=256) :: key, values
INTEGER :: comma_index

line = "value, 5000, 2000           "

print *, trim(line)

! find the index of the comma
comma_index = index(line, ",")
!print *, comma_index
! PRINT *, line(1:comma_index-1)
! key is the part to the left of the first comma. After is one or more values
key = line(1:comma_index-1)
values =
PRINT *, line(comma_index+1:len(line))

end program test
