//
//  DataSeeder.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import Foundation
import SwiftData

@MainActor
enum DataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        let relativesDescriptor = FetchDescriptor<Relative>()
        let templatesDescriptor = FetchDescriptor<ResponseTemplate>()
        let holidayDescriptor = FetchDescriptor<HolidayPlan>()
        let checkInDescriptor = FetchDescriptor<CheckInStatus>()

        let hasRelatives = (try? context.fetch(relativesDescriptor).isEmpty) == false
        let hasTemplates = (try? context.fetch(templatesDescriptor).isEmpty) == false
        let hasHolidays = (try? context.fetch(holidayDescriptor).isEmpty) == false
        let hasCheckIn = (try? context.fetch(checkInDescriptor).isEmpty) == false

        if !hasRelatives {
            let items: [Relative] = [
                Relative(
                    name: "姨妈",
                    relation: "母系亲属",
                    strategy: "设限",
                    tags: ["催婚", "比较"],
                    notes: "只在节日回复",
                    energyCost: 4,
                    lastContact: Calendar.current.date(byAdding: .day, value: -40, to: Date()),
                    boundaryChannel: "仅文字",
                    forbiddenTopics: ["婚育", "收入", "房车"],
                    moneyRule: "不借钱，不担保",
                    failPolicy: "第一次提醒，第二次设限，第三次断联"
                ),
                Relative(
                    name: "堂哥",
                    relation: "父系亲属",
                    strategy: "降频",
                    tags: ["借钱"],
                    notes: "一年两次问候",
                    energyCost: 3,
                    lastContact: Calendar.current.date(byAdding: .day, value: -120, to: Date()),
                    boundaryChannel: "节日问候",
                    forbiddenTopics: ["借钱", "投资"],
                    moneyRule: "随礼上限 200",
                    failPolicy: "再次索取则停止回应"
                ),
                Relative(
                    name: "二姨",
                    relation: "母系亲属",
                    strategy: "断联",
                    tags: ["情绪勒索", "高频来电"],
                    notes: "已静音群聊",
                    energyCost: 5,
                    lastContact: Calendar.current.date(byAdding: .day, value: -300, to: Date()),
                    boundaryChannel: "不接电话",
                    forbiddenTopics: ["家庭评价"],
                    moneyRule: "不涉及金钱",
                    failPolicy: "继续骚扰则拉黑"
                )
            ]
            items.forEach { context.insert($0) }
        }

        if !hasTemplates {
            let templates: [ResponseTemplate] = [
                ResponseTemplate(
                    title: "催婚：中性回应",
                    category: "催婚",
                    tone: "中性",
                    content: "我目前把精力放在工作和休息上，暂时不聊这个话题。之后有计划会告诉大家。"
                ),
                ResponseTemplate(
                    title: "借钱：简短拒绝",
                    category: "借钱",
                    tone: "坚定",
                    content: "这类事情我这边一律不借不担保，抱歉。"
                ),
                ResponseTemplate(
                    title: "比较：转移话题",
                    category: "比较",
                    tone: "柔和",
                    content: "每个人节奏不一样，我先把自己顾好。你最近怎么样？"
                ),
                ResponseTemplate(
                    title: "群聊收口",
                    category: "群聊",
                    tone: "中性",
                    content: "我这边先去忙了，之后再聊。"
                ),
                ResponseTemplate(
                    title: "父母转达版",
                    category: "父母转达",
                    tone: "柔和",
                    content: "我最近状态一般，想把精力放在工作和休息上，麻烦您帮我跟亲戚说一声别担心。"
                )
            ]
            templates.forEach { context.insert($0) }
        }

        if !hasHolidays {
            let holidays: [HolidayPlan] = [
                HolidayPlan(
                    name: "春节",
                    greetingShort: "新年快乐，身体健康。",
                    greetingLong: "新的一年希望大家都健康平安，我这边最近比较忙，等稍微空一点再多联系。"
                ),
                HolidayPlan(
                    name: "中秋",
                    greetingShort: "中秋快乐，注意保重。",
                    greetingLong: "中秋快乐，最近工作节奏紧，先祝大家团圆安康。"
                ),
                HolidayPlan(
                    name: "生日",
                    greetingShort: "生日快乐，顺心如意。",
                    greetingLong: "祝生日快乐，健康平安，工作顺利。"
                )
            ]
            holidays.forEach { context.insert($0) }
        }

        if !hasCheckIn {
            let status = CheckInStatus(
                lastCheckIn: Calendar.current.date(byAdding: .hour, value: -20, to: Date()) ?? Date(),
                safeWindowHours: 72,
                hardTimeoutDays: 7,
                paused: false,
                allowConcernRequests: true,
                showAmberToObserver: false,
                observerName: "父母",
                delegateName: "可信联系人",
                sharePin: "",
                shareExpiresAt: nil,
                shareAlias: "我的状态"
            )
            context.insert(status)
        }
    }
}
