package com.ruoyi.basedata.service;

import java.util.List;
import com.ruoyi.basedata.domain.MesEmployee;

/**
 * 员工信息 服务层
 * 
 * @author liansu
 */
public interface IMesEmployeeService
{
    /**
     * 查询员工列表
     */
    public List<MesEmployee> selectEmployeeList(MesEmployee employee);

    /**
     * 通过员工ID查询员工信息
     */
    public MesEmployee selectEmployeeById(Long id);

    /**
     * 校验员工编号是否唯一
     */
    public boolean checkEmpCodeUnique(MesEmployee employee);

    /**
     * 新增员工
     */
    public int insertEmployee(MesEmployee employee);

    /**
     * 修改员工
     */
    public int updateEmployee(MesEmployee employee);

    /**
     * 批量删除员工
     */
    public int deleteEmployeeByIds(Long[] ids);
}
