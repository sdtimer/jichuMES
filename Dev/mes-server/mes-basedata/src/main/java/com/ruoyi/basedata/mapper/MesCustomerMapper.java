package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesCustomer;

/**
 * 客户信息 数据层
 * 
 * @author liansu
 */
public interface MesCustomerMapper
{
    /**
     * 查询客户列表
     * 
     * @param customer 客户信息
     * @return 客户集合
     */
    public List<MesCustomer> selectCustomerList(MesCustomer customer);

    /**
     * 通过客户ID查询客户信息
     * 
     * @param id 客户ID
     * @return 客户信息
     */
    public MesCustomer selectCustomerById(Long id);

    /**
     * 校验客户编码是否唯一
     * 
     * @param customerCode 客户编码
     * @return 客户信息
     */
    public MesCustomer checkCustomerCodeUnique(String customerCode);

    /**
     * 查询客户关联的生产订单数量
     * 
     * @param customerId 客户ID
     * @return 关联订单数量
     */
    public int countOrderByCustomerId(Long customerId);

    /**
     * 新增客户
     * 
     * @param customer 客户信息
     * @return 结果
     */
    public int insertCustomer(MesCustomer customer);

    /**
     * 修改客户
     * 
     * @param customer 客户信息
     * @return 结果
     */
    public int updateCustomer(MesCustomer customer);

    /**
     * 批量删除客户
     * 
     * @param ids 需要删除的客户ID
     * @return 结果
     */
    public int deleteCustomerByIds(Long[] ids);
}
