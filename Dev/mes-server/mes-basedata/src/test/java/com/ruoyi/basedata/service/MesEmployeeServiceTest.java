package com.ruoyi.basedata.service;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import com.ruoyi.basedata.domain.MesEmployee;
import com.ruoyi.basedata.mapper.MesEmployeeMapper;
import com.ruoyi.basedata.service.impl.MesEmployeeServiceImpl;
import com.ruoyi.common.exception.ServiceException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * 员工Service单元测试
 */
@ExtendWith(MockitoExtension.class)
public class MesEmployeeServiceTest
{
    @InjectMocks
    private MesEmployeeServiceImpl employeeService;

    @Mock
    private MesEmployeeMapper employeeMapper;

    private MesEmployee employee;

    @BeforeEach
    public void setUp()
    {
        employee = new MesEmployee();
        employee.setId(1L);
        employee.setEmpCode("EMP001");
        employee.setEmpName("张三");
        employee.setPosition("OPERATOR");
        employee.setStatus(1);
    }

    @Test
    public void testSelectEmployeeList()
    {
        List<MesEmployee> list = new ArrayList<>();
        list.add(employee);
        when(employeeMapper.selectEmployeeList(any(MesEmployee.class))).thenReturn(list);

        List<MesEmployee> result = employeeService.selectEmployeeList(new MesEmployee());
        assertEquals(1, result.size());
        assertEquals("EMP001", result.get(0).getEmpCode());
    }

    @Test
    public void testSelectEmployeeById()
    {
        when(employeeMapper.selectEmployeeById(1L)).thenReturn(employee);

        MesEmployee result = employeeService.selectEmployeeById(1L);
        assertNotNull(result);
        assertEquals("张三", result.getEmpName());
        assertEquals("OPERATOR", result.getPosition());
    }

    @Test
    public void testCheckEmpCodeUnique_NotExists()
    {
        MesEmployee newEmp = new MesEmployee();
        newEmp.setEmpCode("EMP002");
        when(employeeMapper.checkEmpCodeUnique("EMP002")).thenReturn(null);

        assertTrue(employeeService.checkEmpCodeUnique(newEmp));
    }

    @Test
    public void testCheckEmpCodeUnique_Exists()
    {
        MesEmployee newEmp = new MesEmployee();
        newEmp.setEmpCode("EMP001");
        when(employeeMapper.checkEmpCodeUnique("EMP001")).thenReturn(employee);

        assertFalse(employeeService.checkEmpCodeUnique(newEmp));
    }

    @Test
    public void testCheckEmpCodeUnique_UpdateSelf()
    {
        MesEmployee updateEmp = new MesEmployee();
        updateEmp.setId(1L);
        updateEmp.setEmpCode("EMP001");
        when(employeeMapper.checkEmpCodeUnique("EMP001")).thenReturn(employee);

        assertTrue(employeeService.checkEmpCodeUnique(updateEmp));
    }

    @Test
    public void testInsertEmployee()
    {
        when(employeeMapper.insertEmployee(any(MesEmployee.class))).thenReturn(1);
        assertEquals(1, employeeService.insertEmployee(employee));
        verify(employeeMapper).insertEmployee(employee);
    }

    @Test
    public void testUpdateEmployee()
    {
        when(employeeMapper.updateEmployee(any(MesEmployee.class))).thenReturn(1);
        assertEquals(1, employeeService.updateEmployee(employee));
        verify(employeeMapper).updateEmployee(employee);
    }

    @Test
    public void testDeleteEmployeeByIds()
    {
        Long[] ids = {1L, 2L};
        when(employeeMapper.selectEmployeeById(anyLong())).thenReturn(employee);
        when(employeeMapper.countWorkOrderRefsByEmployeeId(anyLong())).thenReturn(0);
        when(employeeMapper.countWorkReportRefsByEmployeeId(anyLong())).thenReturn(0);
        when(employeeMapper.deleteEmployeeByIds(ids)).thenReturn(2);

        assertEquals(2, employeeService.deleteEmployeeByIds(ids));
    }

    @Test
    public void testDeleteEmployeeByIds_WithRefsThrows()
    {
        Long[] ids = {1L};
        when(employeeMapper.selectEmployeeById(1L)).thenReturn(employee);
        when(employeeMapper.countWorkOrderRefsByEmployeeId(1L)).thenReturn(0);
        when(employeeMapper.countWorkReportRefsByEmployeeId(1L)).thenReturn(2);

        assertThrows(ServiceException.class, () -> employeeService.deleteEmployeeByIds(ids));
    }
}
