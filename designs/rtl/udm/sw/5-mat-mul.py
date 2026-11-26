# hw model - synthesizable operations only
import udm
from udm import *

def mat_mul(x, yt):
    
    res = []
    pp = []
    
    # stage 0 - partial products generation
    for row_x in x:
        pp_row = []
        for row_yt in yt:
            pp_partial = []
            for elem_num in range(0, len(row_x)):
                pp_partial.append(row_x[elem_num] * row_yt[elem_num])
            pp_row.append(pp_partial)
        pp.append(pp_row)
    
    # stage 1: final sum 
    for pp_row in pp:
        res_row = []
        for pp_col in pp_row:
            product = 0
            for pp_elem in pp_col:
                product = product + pp_elem
            res_row.append(product)
        res.append(res_row)
    
    return res


# generating test stimulus
x  = [[1, 2, 3, 4], [5, 6, 7, 8]]
yt = [[1, 3, 5, 7], [2, 4, 6, 8]]

res = mat_mul(x, yt)

print("x: ", x)
print("yt: ", yt)
print("result_sw: ", res)

udm = udm('/dev/ttyUSB1', 921600)
MAT_A_ADDR = 0x10000000
MAT_B_ADDR = 0x10000020
MAT_C_ADDR = 0x10000040

# Матрица A: 2x4
for i in range(2):
    for j in range(4):
        index = i * 4 + j
        udm.wr32(MAT_A_ADDR + index * 4, x[i][j])

# Матрица B^T: 2x4
for i in range(2):
    for j in range(4):
        index = i * 4 + j
        udm.wr32(MAT_B_ADDR + index * 4, yt[i][j])

# Чтение результата
res_fpga = [
    udm.rd32(MAT_C_ADDR + i * 4)
    for i in range(4)
]

print("result_fpga:", res_fpga)