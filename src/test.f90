program test
implicit none

CHARACTER(len=20) :: line, var_name
INTEGER :: value, comma_index

line = "value, 5000           "

print *, trim(line)

! find the index of the comma
comma_index = index(line, ",")
print *, comma_index
end program test
