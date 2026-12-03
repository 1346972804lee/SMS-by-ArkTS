export const Category:string[] = [
  '日常用品',
  '药品',
  '电器',
  '贵重物品',
  '证件',
  '文件',
  '衣物',
  '保健品',
  '配件',
  '工具',
  '其他']

export class Item {
  id: string;
  name: string;
  location: string;
  count: number;
  category: string;
  note?: string;

  constructor(id:string, name: string, location: string, count: number, category: string, note?: string) {
    this.id = id;
    this.name = name;
    this.location = location;
    this.count = count;
    this.category = category;
    this.note = note;
  }
}