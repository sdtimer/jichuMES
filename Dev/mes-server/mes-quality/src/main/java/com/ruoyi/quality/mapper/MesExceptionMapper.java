package com.ruoyi.quality.mapper;

import java.util.List;
import com.ruoyi.quality.domain.MesException;

/**
 * 异常记录Mapper接口
 * 
 * @author liansu
 */
public interface MesExceptionMapper
{
    /**
     * 查询异常记录列表
     */
    public List<MesException> selectExceptionList(MesException exception);

    /**
     * 根据ID查询异常记录
     */
    public MesException selectExceptionById(Long id);

    /**
     * 查询未关闭的异常记录
     */
    public List<MesException> selectOpenExceptions();

    /**
     * 新增异常记录
     */
    public int insertException(MesException exception);

    /**
     * 修改异常记录
     */
    public int updateException(MesException exception);

    /**
     * 删除异常记录
     */
    public int deleteExceptionById(Long id);

    /**
     * 批量删除异常记录
     */
    public int deleteExceptionByIds(Long[] ids);

    /**
     * 按状态统计异常记录数
     */
    public int countByStatus(String status);

    /**
     * 统计异常记录总数
     */
    public int countAll();
}
