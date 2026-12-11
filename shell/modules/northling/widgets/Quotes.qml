pragma Singleton

// Цитаты настоящих людей. Свои — в ~/.config/northling/quotes.json:
// [{"text": "…", "author": "…"}]
// Песенных строчек здесь нет намеренно: только высказывания, письма и классика.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    readonly property var builtin: [
        {
            text: "Поехали!",
            author: "Ю. А. Гагарин, 12 апреля 1961"
        },
        {
            text: "Рукописи не горят.",
            author: "М. А. Булгаков, «Мастер и Маргарита»"
        },
        {
            text: "Никогда и ничего не просите! Сами предложат и сами всё дадут.",
            author: "М. А. Булгаков, «Мастер и Маргарита»"
        },
        {
            text: "Безумству храбрых поём мы песню!",
            author: "М. Горький, «Песня о Буревестнике»"
        },
        {
            text: "Рождённый ползать — летать не может!",
            author: "М. Горький, «Песня о Соколе»"
        },
        {
            text: "Хотели как лучше, а получилось как всегда.",
            author: "В. С. Черномырдин, 1993"
        },
        {
            text: "Никогда такого не было, и вот опять.",
            author: "В. С. Черномырдин (приписывают)"
        },
        {
            text: "Красота — это страшная сила.",
            author: "Ф. Г. Раневская, «Подкидыш»"
        },
        {
            text: "Никто не обнимет необъятного.",
            author: "Козьма Прутков, «Плоды раздумья»"
        },
        {
            text: "Если у тебя есть фонтан, заткни его: дай отдохнуть и фонтану.",
            author: "Козьма Прутков, «Плоды раздумья»"
        },
        {
            text: "Любви все возрасты покорны.",
            author: "А. С. Пушкин, «Евгений Онегин»"
        },
        {
            text: "Послушайте! Ведь, если звёзды зажигают — значит — это кому-нибудь нужно?",
            author: "В. В. Маяковский, «Послушайте!»"
        },
        {
            text: "Семь раз отмерь, один раз отрежь.",
            author: "Русская пословица"
        },
        {
            text: "Утро вечера мудренее.",
            author: "Русская пословица"
        },
        {
            text: "Не имей сто рублей, а имей сто друзей.",
            author: "Русская пословица"
        },
        {
            text: "Ничего не понятно, но очень интересно.",
            author: "Интернет-фольклор"
        },
        {
            text: "Волков бояться — в лес не ходить.",
            author: "Русская пословица"
        },
        {
            text: "Тише едешь — дальше будешь.",
            author: "Русская пословица"
        },
        {
            text: "Краткость — сестра таланта.",
            author: "А. П. Чехов, письмо брату, 1889"
        },
        {
            text: "В человеке должно быть всё прекрасно: и лицо, и одежда, и душа, и мысли.",
            author: "А. П. Чехов, «Дядя Ваня»"
        },
        {
            text: "Красота спасёт мир.",
            author: "Ф. М. Достоевский, «Идиот»"
        },
        {
            text: "Все счастливые семьи похожи друг на друга, каждая несчастливая семья несчастлива по-своему.",
            author: "Л. Н. Толстой, «Анна Каренина»"
        },
        {
            text: "Счастливые часов не наблюдают.",
            author: "А. С. Грибоедов, «Горе от ума»"
        },
        {
            text: "И какой же русский не любит быстрой езды?",
            author: "Н. В. Гоголь, «Мёртвые души»"
        },
        {
            text: "Если хочешь быть счастливым, будь им.",
            author: "Козьма Прутков"
        },
        {
            text: "Зри в корень!",
            author: "Козьма Прутков"
        },
        {
            text: "I can resist everything except temptation.",
            author: "Oscar Wilde"
        },
        {
            text: "We are all in the gutter, but some of us are looking at the stars.",
            author: "Oscar Wilde"
        },
        {
            text: "I was put on this earth to play guitar and write songs.",
            author: "Noel Gallagher"
        },
        {
            text: "Enjoy the scenery on the way.",
            author: "Noel Gallagher"
        },
        {
            text: "I don't live to work; I work to live.",
            author: "Noel Gallagher"
        },
        {
            text: "Creativity is a fundamental part of being human.",
            author: "Jarvis Cocker"
        },
        {
            text: "We only have a finite amount of time to do the things we do.",
            author: "Jarvis Cocker"
        },
        {
            text: "Не хочу оказаться нудным — для меня это самое страшное.",
            author: "Михаил Жванецкий, интервью"
        },
        {
            text: "В моём возрасте ты больше доволен, чем счастлив.",
            author: "Михаил Жванецкий, интервью 2018"
        }
    ]

    property var own: []
    readonly property var all: builtin.concat(own)

    FileView {
        path: `${Quickshell.env("XDG_CONFIG_HOME") || `${Paths.home}/.config`}/northling/quotes.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const list = JSON.parse(text());
                root.own = Array.isArray(list) ? list.filter(q => q.text && q.author) : [];
            } catch (e) {
                console.warn("quotes.json:", e);
            }
        }
    }
}
