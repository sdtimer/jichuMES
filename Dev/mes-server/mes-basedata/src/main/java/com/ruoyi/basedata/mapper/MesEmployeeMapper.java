package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesEmployee;

/**
 * 员工信息 数据层
 * 
 * @author liansu
 */
public interface MesEmployeeMapper
{
    /**
     * 查询员工列表
     * 
     * @param employee 员工信息
     * @return 员工集合
     */
    public List<MesEmployee> selectEmployeeList(MesEmployee employee);

    /**
     * 通过员工ID查询员工信息
     * 
     * @param id 员工ID
     * @return 员工信息
     */
    public MesEmployee selectEmployeeById(Long id);

    /**
     * 校验员工编号是否唯一
     * 
     * @param empCode 员工编号
     * @return 员工信息
     */
    public MesEmployee checkEmpCodeUnique(String empCode);

    /**
     * 新增员工
     * 
     * @param employee 员工信息
     * @return 结果
     */
    public int insertEmployee(MesEmployee employee);

    /**
     * 修改员工
     * 
     * @param employee 员工信息
     * @return 结果
     */
    public int updateEmployee(MesEmployee employee);

    /**
     * 批量删除员工
     * 
     * @param ids 需要删除的员工ID
     * @return 结果
     */
    public int deleteEmployeeByIds(Long[] ids);

    /**
     * 统计工单对员工的引用
     *
     * @param employeeId 员工ID
     * @return 引用数量
     */
    public int countWorkOrderRefsByEmployeeId(Long employeeId);

    /**
     * 统计报工记录对员工的引用
     *
     * @param employeeId 员工ID
     * @return 引用数量
     */
    public int countWorkReportRefsByEmployeeId(Long employeeId);
}
