import Foundation

struct City: Identifiable, Codable, Equatable, Hashable {
    let id = UUID()
    let name: String       // Chinese name
    let nameEn: String     // English name for API
    let province: String
    
    static let popularCities: [City] = [
        // 广东地区城市（优先展示）
        City(name: "广州", nameEn: "Guangzhou", province: "广东"),
        City(name: "深圳", nameEn: "Shenzhen", province: "广东"),
        City(name: "东莞", nameEn: "Dongguan", province: "广东"),
        City(name: "珠海", nameEn: "Zhuhai", province: "广东"),
        
        // 直辖市
        City(name: "北京", nameEn: "Beijing", province: "北京"),
        City(name: "上海", nameEn: "Shanghai", province: "上海"),
        City(name: "天津", nameEn: "Tianjin", province: "天津"),
        City(name: "重庆", nameEn: "Chongqing", province: "重庆"),
        
        // 其他省会城市
        City(name: "成都", nameEn: "Chengdu", province: "四川"),
        City(name: "杭州", nameEn: "Hangzhou", province: "浙江"),
        City(name: "武汉", nameEn: "Wuhan", province: "湖北"),
        City(name: "西安", nameEn: "Xi'an", province: "陕西"),
        City(name: "南京", nameEn: "Nanjing", province: "江苏"),
        City(name: "长沙", nameEn: "Changsha", province: "湖南"),
        City(name: "郑州", nameEn: "Zhengzhou", province: "河南"),
        City(name: "济南", nameEn: "Jinan", province: "山东"),
        City(name: "沈阳", nameEn: "Shenyang", province: "辽宁"),
        City(name: "哈尔滨", nameEn: "Harbin", province: "黑龙江"),
        City(name: "长春", nameEn: "Changchun", province: "吉林"),
        City(name: "太原", nameEn: "Taiyuan", province: "山西"),
        City(name: "石家庄", nameEn: "Shijiazhuang", province: "河北"),
        City(name: "合肥", nameEn: "Hefei", province: "安徽"),
        City(name: "福州", nameEn: "Fuzhou", province: "福建"),
        City(name: "南昌", nameEn: "Nanchang", province: "江西"),
        City(name: "昆明", nameEn: "Kunming", province: "云南"),
        City(name: "贵阳", nameEn: "Guiyang", province: "贵州"),
        City(name: "南宁", nameEn: "Nanning", province: "广西"),
        City(name: "海口", nameEn: "Haikou", province: "海南"),
        City(name: "兰州", nameEn: "Lanzhou", province: "甘肃"),
        City(name: "西宁", nameEn: "Xining", province: "青海"),
        City(name: "银川", nameEn: "Yinchuan", province: "宁夏"),
        City(name: "乌鲁木齐", nameEn: "Urumqi", province: "新疆"),
        City(name: "呼和浩特", nameEn: "Hohhot", province: "内蒙古"),
        City(name: "拉萨", nameEn: "Lhasa", province: "西藏"),
        
        // 热门旅游城市
        City(name: "苏州", nameEn: "Suzhou", province: "江苏"),
        City(name: "厦门", nameEn: "Xiamen", province: "福建"),
        City(name: "青岛", nameEn: "Qingdao", province: "山东"),
        City(name: "大连", nameEn: "Dalian", province: "辽宁"),
        City(name: "宁波", nameEn: "Ningbo", province: "浙江"),
        City(name: "无锡", nameEn: "Wuxi", province: "江苏"),
        City(name: "三亚", nameEn: "Sanya", province: "海南")
    ]
    
    private enum CodingKeys: String, CodingKey {
        case name, nameEn, province
    }
}
