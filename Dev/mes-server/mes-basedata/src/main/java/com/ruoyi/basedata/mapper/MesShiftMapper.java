package com.ruoyi.basedata.mapper;

import java.util.List;
import com.ruoyi.basedata.domain.MesShift;

/**
 * 班次信息 数据层
 * 
 * @author liansu
 */
public interface MesShiftMapper
{
    /**
     * 查询班次列表
     * 
     * @param shift 班次信息
     * @return 班次集合
     */
    public List<MesShift> selectShiftList(MesShift shift);

    /**
     * 查询所有班次
     * 
     * @return 班次列表
     */
    public List<MesShift> selectShiftAll();

    /**
     * 通过班次ID查询班次信息
     * 
     * @param id 班次ID
     * @return 班次信息
     */
    public MesShift selectShiftById(Long id);

    /**
     * 校验班次编码是否唯一
     * 
     * @param shiftCode 班次编码
     * @return 班次信息
     */
    public MesShift checkShiftCodeUnique(String shiftCode);

    /**
     * 新增班次
     * 
     * @param shift 班次信息
     * @return 结果
     */
    public int insertShift(MesShift shift);

    /**
     * 修改班次
     * 
     * @param shift 班次信息
     * @return 结果
     */
    public int updateShift(MesShift shift);

    /**
     * 批量删除班次
     * 
     * @param ids 需要删除的班次ID
     * @return 结果
     */
    public int deleteShiftByIds(Long[] ids);
}
