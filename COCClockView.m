#import <objc/message.h>
#import <CoreVideo/CoreVideo.h>
#import <CoreGraphics/CoreGraphics.h>
#import <dlfcn.h>
#import <string.h>
#import <math.h>
#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>

#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
#import "COCClockView.h"
#import "Prefs.h"

static NSString *const COCWeatherUpdated = @"COCWeatherUpdated";

#pragma mark - Шрифт для виджетов

static UIFont *COCRounded(CGFloat size, UIFontWeight weight) {
    UIFont *f = [UIFont systemFontOfSize:size weight:weight];
    UIFontDescriptor *d = [f.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    return d ? [UIFont fontWithDescriptor:d size:size] : f;
}

#pragma mark - Собственные цифры (оригинальный набор ColorOS, трассировка с листа 0–9)
//
// Нативные размеры: чаша цифры 68 x 472 (y вниз), шаг между цифрами 91.
// «4», «2», «7» чуть выступают за ячейку, поэтому вид с цифрами имеет поля COC_PADX / COC_PADY.
// Таблицы ниже сгенерированы из листа цифр скриптом vectorize.py — вручную не править.
//
// Растяжение по горизонтали относительно нативных пропорций (1.0 = как на листе):
//   COC_STRETCH_FULL    — «во всю ширину» и вертикальные цифры слева
//   COC_STRETCH_COMPACT — компактный вариант с виджетами сбоку, чуть шире
//



typedef struct { float x, y; } COCPt;

// AUTO-GENERATED (vectorize.py + gen_tables.py) — не править вручную

static const COCPt kG0_0[] = {
    {42.6,470.91}, {33.6,471.66}, {25.6,470.96}, {21.6,469.93}, {18.6,468.84}, {14.6,466.89}, {11.6,464.9}, {8.6,462.2},
    {6.32,459.7}, {4.22,456.7}, {2.19,452.7}, {0.38,446.7}, {-0.19,439.7}, {-0.2,32.7}, {0.11,26.7}, {0.38,24.7},
    {1.43,20.7}, {2.19,18.7}, {4.22,14.7}, {7.18,10.7}, {11.6,6.5}, {16.6,3.43}, {21.6,1.47}, {26.6,0.28},
    {33.6,-0.26}, {41.6,0.31}, {46.6,1.55}, {51.6,3.57}, {54.6,5.27}, {57.6,7.49}, {60.82,10.7}, {63.04,13.7},
    {64.84,16.7}, {67.04,22.7}, {67.85,26.7}, {68.11,30.7}, {68.3,438.7}, {68.11,443.7}, {67.91,445.7}, {66.98,449.7},
    {65.94,452.7}, {63.9,456.7}, {61.77,459.7}, {60.02,461.7}, {56.6,464.76}, {51.6,467.88}, {46.6,469.87}
};
static const COCPt kG0_1[] = {
    {35.67,448.7}, {38.6,447.85}, {40.15,446.7}, {41.9,444.7}, {43.07,441.7}, {43.46,437.7}, {43.46,34.7}, {43.32,31.7},
    {42.83,28.7}, {41.9,26.7}, {41.11,25.7}, {38.6,23.53}, {35.6,22.65}, {33.6,22.5}, {29.6,23.45}, {27.97,24.7},
    {26.6,26.22}, {25.27,28.7}, {24.58,33.7}, {24.57,436.7}, {24.64,438.7}, {25.27,442.7}, {26.22,444.7}, {27.6,446.33},
    {29.6,447.93}, {30.6,448.24}, {33.6,448.88}
};
static const COCPt kG1_0[] = {
    {66.6,467.32}, {2.6,467.46}, {1.6,467.32}, {0.91,466.7}, {0.63,465.7}, {0.63,446.7}, {0.66,445.7}, {1.06,444.7},
    {1.6,444.24}, {2.6,444.16}, {22.6,444.16}, {23.07,443.7}, {23.11,442.7}, {23.11,28.7}, {22.6,27.54}, {4.6,27.54},
    {3.6,27.47}, {2.42,26.7}, {2.23,25.7}, {2.24,5.7}, {2.84,4.7}, {3.6,4.22}, {45.6,4.19}, {46.6,4.24},
    {47.24,4.7}, {47.83,5.7}, {47.86,442.7}, {47.92,443.7}, {48.6,444.16}, {65.6,444.16}, {66.6,444.24}, {67.15,444.7},
    {67.57,445.7}, {67.6,446.7}, {67.6,465.7}, {67.3,466.7}
};
static const COCPt kG2_0[] = {
    {74.6,468.97}, {73.6,469.42}, {72.6,469.46}, {6.6,469.46}, {4.6,469.1}, {4.23,468.7}, {4.09,467.7}, {4.26,446.7},
    {4.89,443.7}, {5.32,439.7}, {6.87,430.7}, {9.29,413.7}, {9.92,410.7}, {12.33,393.7}, {13.88,384.7}, {18.28,354.7},
    {18.91,351.7}, {23.31,321.7}, {23.94,318.7}, {27.27,295.7}, {27.9,292.7}, {32.3,262.7}, {32.93,259.7}, {35.35,242.7},
    {35.82,240.7}, {37.33,229.7}, {39.94,213.7}, {42.91,189.7}, {43.81,176.7}, {44,168.7}, {44.01,35.7}, {43.66,32.7},
    {43.07,30.7}, {42.05,28.7}, {39.6,26.28}, {37.6,25.35}, {35.6,25.12}, {32.6,25.19}, {31.6,25.33}, {29.6,26.23},
    {27.6,27.98}, {26.3,29.7}, {25.27,32.7}, {25.07,36.7}, {24.95,199.7}, {24.6,200.09}, {23.6,200.52}, {22.6,200.57},
    {1.6,200.52}, {0.26,199.7}, {0.14,198.7}, {0.22,31.7}, {1.16,25.7}, {2.35,21.7}, {4.26,17.7}, {6.26,14.7},
    {8.6,12.06}, {12.6,8.44}, {17.6,5.55}, {23.6,3.36}, {28.6,2.36}, {34.6,2.11}, {41.6,2.53}, {45.6,3.38},
    {48.6,4.35}, {54.6,7.26}, {58.6,10.23}, {62.73,14.7}, {65.79,19.7}, {67,22.7}, {67.89,25.7}, {68.79,31.7},
    {68.92,34.7}, {68.92,166.7}, {68.74,175.7}, {67.92,188.7}, {65.91,203.7}, {28.3,445.7}, {28.6,446}, {29.6,446.16},
    {73.6,446.18}, {74.56,446.7}, {75.03,447.7}, {75.04,467.7}, {74.86,468.7}
};
static const COCPt kG3_0[] = {
    {42.6,470.98}, {34.6,471.66}, {26.6,471.07}, {22.6,470.12}, {19.6,469.11}, {13.6,466.08}, {10.6,463.78}, {8.38,461.7},
    {5.21,457.7}, {3.43,454.7}, {1.18,448.7}, {0.37,444.7}, {0.1,440.7}, {0.08,302.7}, {0.09,301.7}, {0.6,300.8},
    {1.6,300.28}, {23.6,300.3}, {24.97,301.7}, {25.15,440.7}, {26.11,443.7}, {27.3,445.7}, {28.6,446.98}, {30.6,448.12},
    {34.6,448.71}, {38.6,447.92}, {41.31,445.7}, {42.7,443.7}, {43.09,442.7}, {43.9,438.7}, {43.86,259.7}, {43.04,255.7},
    {42.11,253.7}, {40.6,251.56}, {37.6,249.36}, {33.6,248.3}, {16.6,248.06}, {16.23,247.7}, {15.93,245.7}, {15.93,223.7},
    {15.97,222.7}, {16.48,221.7}, {17.6,221.3}, {33.6,221.22}, {35.6,220.95}, {37.6,220.18}, {39.6,219.04}, {41.73,216.7},
    {43.08,213.7}, {43.86,209.7}, {43.92,33.7}, {43.75,31.7}, {43.01,28.7}, {41.98,26.7}, {39.6,24.34}, {37.6,23.4},
    {35.6,23.14}, {32.6,23.17}, {31.6,23.28}, {29.6,24.17}, {27.6,25.82}, {26.21,27.7}, {25.42,29.7}, {25.09,31.7},
    {24.92,170.7}, {23.6,171.88}, {22.6,171.94}, {1.6,171.92}, {0.6,171.35}, {0.12,170.7}, {0.08,169.7}, {0.08,32.7},
    {0.43,26.7}, {1.25,22.7}, {2.23,19.7}, {4.17,15.7}, {5.43,13.7}, {7.6,11.03}, {9.87,8.7}, {12.6,6.35},
    {17.6,3.45}, {23.6,1.31}, {28.6,0.34}, {32.6,0.14}, {39.6,0.29}, {45.6,1.44}, {48.6,2.42}, {52.6,4.23},
    {54.6,5.32}, {58.6,8.32}, {61.86,11.7}, {64,14.7}, {66.07,18.7}, {66.9,20.7}, {67.98,24.7}, {68.78,32.7},
    {68.69,207.7}, {67.91,214.7}, {66.84,218.7}, {65.05,222.7}, {63.88,224.7}, {60.6,228.55}, {58.29,230.7}, {56.6,232.09},
    {52.14,234.7}, {53.6,235.95}, {54.6,236.35}, {57.6,238.39}, {59.1,239.7}, {62.03,242.7}, {64.08,245.7}, {66.92,251.7},
    {67.97,255.7}, {68.65,261.7}, {68.71,440.7}, {68.03,446.7}, {66.99,450.7}, {64.81,455.7}, {62.06,459.7}, {57.6,464.2},
    {53.6,467.02}, {49.6,468.93}, {46.6,469.98}
};
static const COCPt kG4_0[] = {
    {58.6,469.32}, {37.6,469.37}, {36.6,469.33}, {35.43,468.7}, {35.17,466.7}, {35.17,394.7}, {34.6,394.13}, {-6.4,394.13},
    {-7.4,394.04}, {-8.42,392.7}, {-8.48,370.7}, {-7.7,359.7}, {-5.08,327.7}, {-1.65,280.7}, {-1.1,275.7}, {-0.66,267.7},
    {-0.1,262.7}, {0.33,254.7}, {2.88,223.7}, {3.32,215.7}, {5.86,184.7}, {6.3,176.7}, {6.86,171.7}, {8.29,150.7},
    {10.91,118.7}, {11.28,111.7}, {12.91,92.7}, {15.34,58.7}, {15.89,53.7}, {16.33,45.7}, {16.89,40.7}, {19.32,6.7},
    {19.55,4.7}, {20.06,3.7}, {20.6,3.25}, {58.6,3.22}, {59.33,3.7}, {59.93,4.7}, {59.95,369.7}, {60.6,370.64},
    {74.6,370.64}, {75.6,370.8}, {76.71,371.7}, {76.88,372.7}, {76.88,391.7}, {76.83,392.7}, {75.6,394.07}, {60.6,394.13},
    {59.95,394.7}, {59.94,467.7}, {59.6,468.7}
};
static const COCPt kG4_1[] = {
    {35.97,369.7}, {37.51,68.7}, {37.6,46.2}, {15.11,369.7}, {15.6,370.64}, {16.6,370.64}, {34.6,370.64}, {35.6,370.4}
};
static const COCPt kG5_0[] = {
    {43.6,468.61}, {35.6,469.35}, {27.6,468.82}, {22.6,467.63}, {17.6,465.66}, {15.6,464.59}, {12.6,462.59}, {9.6,459.88},
    {7.34,457.4}, {5.24,454.4}, {3.21,450.4}, {2.5,448.4}, {1.43,444.4}, {1.13,442.4}, {0.8,435.4}, {0.8,312.4},
    {0.87,311.4}, {1.45,310.4}, {2.6,310.04}, {23.6,310.04}, {24.6,310.19}, {25.5,311.4}, {25.6,434.4}, {26.35,440.4},
    {27.29,442.4}, {28.1,443.4}, {29.6,444.84}, {30.6,445.43}, {31.6,445.87}, {34.6,446.4}, {38.6,445.85}, {40.6,444.8},
    {42.81,442.4}, {44.04,439.4}, {44.46,434.4}, {44.45,207.4}, {43.94,202.4}, {43.06,200.4}, {41.6,198.43}, {39.6,196.9},
    {37.6,196.07}, {34.6,195.89}, {32.6,196.07}, {30.6,196.88}, {28.6,198.1}, {27.35,199.4}, {26.16,201.4}, {25.46,203.4},
    {25.14,205.4}, {25.12,239.4}, {24.6,240.66}, {23.6,240.95}, {2.6,240.96}, {1.6,240.9}, {0.94,240.4}, {0.46,239.4},
    {0.44,4.4}, {0.47,3.4}, {1.02,2.4}, {1.6,1.95}, {67.6,1.89}, {68.6,1.94}, {69.21,2.4}, {69.77,3.4},
    {69.8,23.4}, {69.49,24.4}, {68.6,25.12}, {26.6,25.24}, {25.6,25.29}, {25.12,26.4}, {25.12,177.4}, {25.6,178.51},
    {27.6,177.05}, {29.6,175.95}, {33.6,174.24}, {37.6,173.26}, {40.6,172.94}, {44.6,172.94}, {47.6,173.24}, {51.6,174.13},
    {54.6,175.32}, {56.6,176.4}, {59.36,178.4}, {61.6,180.6}, {63.83,183.4}, {64.99,185.4}, {66.75,189.4}, {67.94,193.4},
    {68.79,198.4}, {69.05,201.4}, {69.3,435.4}, {69.01,442.4}, {67.94,447.4}, {65.95,452.4}, {64.82,454.4}, {60.95,459.4},
    {58.6,461.64}, {55.6,463.84}, {52.6,465.54}, {47.6,467.55}
};
static const COCPt kG6_0[] = {
    {42.6,470.65}, {34.6,471.35}, {26.6,470.8}, {22.6,469.85}, {19.6,468.83}, {16.6,467.51}, {13.6,465.82}, {10.6,463.61},
    {7.33,460.4}, {4.36,456.4}, {3.23,454.4}, {1.23,449.4}, {0.3,445.4}, {-0.07,439.4}, {-0.08,33.4}, {0.12,27.4},
    {0.36,25.4}, {1.32,21.4}, {3.37,16.4}, {5.21,13.4}, {9.6,8.36}, {13.6,5.21}, {15.6,4.04}, {19.6,2.24},
    {22.6,1.23}, {27.6,0.14}, {31.6,-0.15}, {39.6,0.01}, {45.6,1.23}, {48.6,2.24}, {52.6,4.03}, {54.6,5.21},
    {58.6,8.36}, {62.97,13.4}, {64.77,16.4}, {65.66,18.4}, {66.79,21.4}, {67.92,26.4}, {68.19,31.4}, {68.2,171.4},
    {68.03,172.4}, {67.6,172.84}, {66.6,173.03}, {45.6,173.04}, {44.6,172.94}, {43.98,172.4}, {43.67,171.4}, {43.66,34.4},
    {43.08,29.4}, {42.8,28.4}, {41.74,26.4}, {39.6,24.19}, {37.6,23.18}, {36.6,22.94}, {31.6,22.95}, {30.6,23.22},
    {28.6,24.31}, {27.35,25.4}, {26.6,26.49}, {25.2,29.4}, {24.78,33.4}, {24.76,203.4}, {25.6,204.2}, {27.6,203},
    {31.6,201.15}, {35.6,200.04}, {41.6,199.65}, {46.6,199.92}, {48.6,200.27}, {51.6,201.11}, {55.6,203}, {58.6,205.11},
    {60.91,207.4}, {63.07,210.4}, {64.76,213.4}, {66.91,219.4}, {67.85,224.4}, {68.09,227.4}, {68.42,438.4}, {68,445.4},
    {66.77,450.4}, {65.07,454.4}, {63.99,456.4}, {61.9,459.4}, {59.6,461.9}, {56.6,464.59}, {51.6,467.64}, {46.6,469.61}
};
static const COCPt kG6_1[] = {
    {38.65,447.4}, {40.13,446.4}, {41.96,444.4}, {42.93,442.4}, {43.65,437.4}, {43.64,233.4}, {42.95,228.4}, {42,226.4},
    {41.19,225.4}, {39.6,223.91}, {38.6,223.3}, {37.6,222.94}, {34.6,222.59}, {30.6,223.12}, {28.6,224.26}, {27.34,225.4},
    {26.07,227.4}, {25.19,229.4}, {24.76,234.4}, {24.77,437.4}, {25.41,442.4}, {26.35,444.4}, {28.6,446.81}, {30.6,447.87},
    {33.6,448.4}, {37.6,447.88}
};
static const COCPt kG7_0[] = {
    {32.6,466.53}, {31.6,467.1}, {30.6,467.16}, {9.6,467.13}, {8.6,466.82}, {8.21,466.4}, {8.12,465.4}, {46.17,28.4},
    {45.6,27.24}, {-5.4,27.12}, {-6.32,26.4}, {-6.62,25.4}, {-6.62,10.4}, {-6.59,5.4}, {-6.01,4.4}, {-5.4,3.94},
    {69.6,3.9}, {70.61,4.4}, {71.07,5.4}, {71.09,24.4}, {70.89,28.4}, {68.29,56.4}, {67.94,62.4}, {66.29,79.4},
    {64.9,97.4}, {64.3,102.4}, {62.91,120.4}, {62.3,125.4}, {61.87,132.4}, {59.27,160.4}, {58.92,166.4}, {58.31,171.4},
    {57.88,178.4}, {56.32,194.4}, {52.94,235.4}, {52.33,240.4}, {51.9,247.4}, {51.29,252.4}, {49.9,270.4}, {49.3,275.4},
    {46.87,305.4}, {44.27,333.4}, {43.92,339.4}, {41.32,367.4}, {40.88,374.4}, {38.28,402.4}, {35.85,432.4}, {35.33,436.4},
    {33.86,455.4}, {33.34,459.4}, {32.98,465.4}
};
static const COCPt kG8_0[] = {
    {42.6,470.61}, {33.6,471.36}, {25.6,470.66}, {21.6,469.63}, {18.6,468.54}, {14.6,466.59}, {11.6,464.6}, {8.6,461.9},
    {6.32,459.4}, {4.22,456.4}, {2.19,452.4}, {0.38,446.4}, {-0.19,439.4}, {-0.2,264.4}, {0.14,257.4}, {1.52,251.4},
    {2.23,249.4}, {4.32,245.4}, {8.6,240.24}, {12.6,236.97}, {15.32,235.4}, {16.52,234.4}, {13.6,232.75}, {10.6,230.67},
    {7.6,227.9}, {5.5,225.4}, {4.18,223.4}, {2.19,219.4}, {1.15,216.4}, {0.13,211.4}, {-0.2,204.4}, {-0.2,33.4},
    {0.14,26.4}, {1.22,21.4}, {3.26,16.4}, {4.43,14.4}, {7.46,10.4}, {9.6,8.21}, {13.6,5.13}, {19.6,2.18},
    {22.6,1.19}, {27.6,0.12}, {31.6,-0.15}, {39.6,0.02}, {45.6,1.27}, {50.6,3.07}, {52.6,4.05}, {55.6,5.95},
    {58.6,8.36}, {63,13.4}, {65.79,18.4}, {66.9,21.4}, {67.85,25.4}, {68.28,31.4}, {68.3,204.4}, {68.03,211.4},
    {67.03,216.4}, {66.02,219.4}, {62.88,225.4}, {60.6,228.06}, {57.6,230.84}, {51.88,234.4}, {52.99,235.4}, {54.6,236.24},
    {58.6,239.19}, {60.84,241.4}, {63.93,245.4}, {65.97,249.4}, {66.99,252.4}, {68.01,257.4}, {68.3,264.4}, {68.3,438.4},
    {68.11,443.4}, {67.91,445.4}, {66.98,449.4}, {65.94,452.4}, {63.9,456.4}, {61.77,459.4}, {60.02,461.4}, {56.6,464.46},
    {51.6,467.58}, {46.6,469.57}
};
static const COCPt kG8_1[] = {
    {37.74,220.4}, {40.6,218.58}, {42.11,216.4}, {42.99,214.4}, {43.45,210.4}, {43.46,34.4}, {43.02,29.4}, {42.14,27.4},
    {40.86,25.4}, {39.6,24.3}, {37.6,23.23}, {36.6,22.96}, {33.6,22.8}, {30.6,23.17}, {28.6,24.19}, {27.26,25.4},
    {25.42,28.4}, {24.6,33.4}, {24.59,210.4}, {25.47,215.4}, {27.31,218.4}, {28.6,219.5}, {30.6,220.56}, {31.6,220.84},
    {35.6,220.92}
};
static const COCPt kG8_2[] = {
    {33.85,448.4}, {37.6,447.85}, {39.6,446.8}, {40.6,445.89}, {41.86,444.4}, {42.82,442.4}, {43.41,438.4}, {43.46,259.4},
    {42.94,254.4}, {42.05,252.4}, {40.6,250.55}, {38.6,248.95}, {36.6,248.17}, {33.6,247.93}, {31.6,248.13}, {29.6,248.92},
    {27.59,250.4}, {26.1,252.4}, {25.18,254.4}, {24.6,258.4}, {24.57,436.4}, {24.63,438.4}, {25.29,442.4}, {26.25,444.4},
    {28.05,446.4}, {29.6,447.5}, {30.6,447.89}
};
static const COCPt kG9_0[] = {
    {42.6,470.59}, {33.6,471.36}, {25.6,470.68}, {21.6,469.67}, {18.6,468.57}, {14.6,466.62}, {11.6,464.61}, {8.6,461.89},
    {6.35,459.4}, {4.27,456.4}, {2.25,452.4}, {1.21,449.4}, {0.29,445.4}, {-0.07,439.4}, {-0.08,300.4}, {-0.04,299.4},
    {0.6,298.19}, {2.6,297.96}, {22.6,297.96}, {23.6,298.12}, {24.35,299.4}, {24.45,438.4}, {25.19,442.4}, {26.16,444.4},
    {26.98,445.4}, {29.6,447.59}, {33.6,448.4}, {37.6,447.84}, {40,446.4}, {41.71,444.4}, {42.63,442.4}, {42.99,441.4},
    {43.21,439.4}, {43.29,267.4}, {42.6,266.84}, {39.6,268.65}, {34.6,270.57}, {28.6,271.57}, {26.6,271.65}, {23.6,271.47},
    {18.6,270.69}, {15.6,269.71}, {11.6,267.66}, {8.88,265.4}, {6.12,262.4}, {4.17,259.4}, {3.17,257.4}, {2.31,255.4},
    {1.15,251.4}, {0.21,246.4}, {-0.03,241.4}, {-0.37,33.4}, {0.17,25.4}, {1.44,20.4}, {2.21,18.4}, {4.3,14.4},
    {7.32,10.4}, {10.6,7.27}, {13.6,5.07}, {19.6,2.14}, {22.6,1.15}, {26.6,0.3}, {31.6,-0.15}, {39.6,0.04},
    {44.6,1.02}, {47.6,1.98}, {52.6,4.19}, {55.6,6.06}, {57.21,7.4}, {59.6,9.62}, {62.87,13.4}, {65.6,18.42},
    {66.75,21.4}, {67.91,26.4}, {68.19,31.4}, {68.2,438.4}, {68.05,443.4}, {66.88,449.4}, {65.82,452.4}, {63.77,456.4},
    {59.93,461.4}, {57.6,463.61}, {54.6,465.82}, {51.6,467.5}, {46.6,469.51}
};
static const COCPt kG9_1[] = {
    {36.27,248.4}, {38.6,247.51}, {39.6,246.82}, {41.76,244.4}, {43.02,241.4}, {43.26,238.4}, {43.3,33.4}, {42.92,29.4},
    {42.07,27.4}, {40.68,25.4}, {39.48,24.4}, {37.6,23.32}, {36.6,22.98}, {33.6,22.79}, {30.6,23.12}, {28.6,24.11},
    {27.17,25.4}, {26.33,26.4}, {25.29,28.4}, {24.41,33.4}, {24.4,237.4}, {24.53,239.4}, {25.4,243.4}, {26.54,245.4},
    {27.6,246.65}, {29.6,247.91}, {31.6,248.62}, {34.6,248.76}
};

typedef struct { const COCPt *v; int n; } COCRing;
static const COCRing kR0[] = { {kG0_0,47}, {kG0_1,27} };
static const COCRing kR1[] = { {kG1_0,36} };
static const COCRing kR2[] = { {kG2_0,85} };
static const COCRing kR3[] = { {kG3_0,123} };
static const COCRing kR4[] = { {kG4_0,51}, {kG4_1,8} };
static const COCRing kR5[] = { {kG5_0,100} };
static const COCRing kR6[] = { {kG6_0,88}, {kG6_1,26} };
static const COCRing kR7[] = { {kG7_0,51} };
static const COCRing kR8[] = { {kG8_0,82}, {kG8_1,25}, {kG8_2,27} };
static const COCRing kR9[] = { {kG9_0,85}, {kG9_1,28} };

static const COCRing *COCRingsFor(unichar ch, int *count) {
    switch (ch) {
        case '0': *count = 2; return kR0;
        case '1': *count = 1; return kR1;
        case '2': *count = 1; return kR2;
        case '3': *count = 1; return kR3;
        case '4': *count = 2; return kR4;
        case '5': *count = 1; return kR5;
        case '6': *count = 2; return kR6;
        case '7': *count = 1; return kR7;
        case '8': *count = 3; return kR8;
        case '9': *count = 2; return kR9;
        default: *count = 0; return NULL;
    }
}


// ===== COC-CORE-BEGIN =====
// Чистая геометрия (без UIKit): раскладка «развёрнуто» / «свёрнуто» и траектория между ними.
// Этот блок компилируется и проверяется отдельно, вне телефона.

#define COC_BW 68.0
#define COC_CH 472.0
#define COC_PITCH 91.0
#define COC_LINEGAP 14.0
#define COC_PADX 10.0
#define COC_PADY 1.0

// Растяжение цифр по горизонтали относительно нативных пропорций листа (1.0 = как на листе):
//   FULL    — «во всю ширину» и вертикальные цифры слева
//   COMPACT — компактный вариант с виджетами сбоку, чуть шире
//   SMALL   — малые часы при уведомлениях (шире и приземистее, как на референсе 1605)
#define COC_STRETCH_FULL 1.43
#define COC_STRETCH_COMPACT 1.60
#define COC_STRETCH_SMALL 2.10

#define COC_MAXW 12
#define COC_TYPES 11   // число типов виджетов
#define COC_CELLS 8    // ячеек для виджетов (вариант 3: 4×2, вариант 1: 6 в колонке)

static inline CGFloat COCBlockW(NSUInteger m) { return (m - 1) * COC_PITCH + COC_BW; }
static inline CGFloat COCBlockH(NSUInteger n) { return n * COC_CH + (n - 1) * COC_LINEGAP; }

// Отношение высота/ширина блока из m цифр в n строк при растяжении stretch.
static inline CGFloat COCAspect(NSUInteger m, NSUInteger n, CGFloat stretch) {
    return COCBlockH(n) / (COCBlockW(m) * stretch);
}

static inline CGFloat COCClamp01(CGFloat x) { return x < 0 ? 0 : (x > 1 ? 1 : x); }
static inline CGFloat COCWin(CGFloat p, CGFloat a, CGFloat b) { return COCClamp01((p - a) / (b - a)); }
static inline CGFloat COCSmooth(CGFloat t) { return t * t * (3 - 2 * t); }
static inline CGFloat COCMix(CGFloat a, CGFloat b, CGFloat t) { return a + (b - a) * t; }

// Положение — по осям отдельно (так получается дуга), размер — по среднему прогрессу.
static CGRect COCMixRect(CGRect a, CGRect b, CGFloat tx, CGFloat ty) {
    CGFloat ts = (tx + ty) * 0.5;
    return CGRectMake(COCMix(a.origin.x, b.origin.x, tx), COCMix(a.origin.y, b.origin.y, ty),
                      COCMix(a.size.width, b.size.width, ts), COCMix(a.size.height, b.size.height, ts));
}

// Рамка вида из двух цифр = блок плюс поля под выступающие части глифов («4», «2», «7»).
static CGRect COCPairFrame(CGRect b) {
    CGFloat px = COC_PADX * b.size.width / COCBlockW(2);
    CGFloat py = COC_PADY * b.size.height / COC_CH;
    return CGRectInset(b, -px, -py);
}

// Блок из 4 цифр в одну строку -> блок часов (цифры 0–1) и блок минут (цифры 2–3).
static void COCSplitBlock4(CGRect b, CGRect *h, CGRect *m) {
    CGFloat f = b.size.width / COCBlockW(4);
    CGFloat w2 = COCBlockW(2) * f;
    *h = CGRectMake(b.origin.x, b.origin.y, w2, b.size.height);
    *m = CGRectMake(b.origin.x + 2 * COC_PITCH * f, b.origin.y, w2, b.size.height);
}

static CGRect COCRectAroundCenter(CGSize s, CGPoint c) {
    return CGRectMake(c.x - s.width / 2, c.y - s.height / 2, s.width, s.height);
}

static CGPoint COCCenter(CGRect r) {
    return CGPointMake(r.origin.x + r.size.width / 2, r.origin.y + r.size.height / 2);
}

typedef struct {
    CGRect R;            // область контента (после отступов и сдвига)
    CGFloat sx, sy;      // растяжение развёрнутых цифр («размер» × «ширина/высота»)
    CGFloat k;           // общий масштаб («размер»)
    CGFloat ws;          // масштаб виджетов
    CGFloat smallK;      // масштаб малых часов
    int style;           // 1, 2 или 3
    int n;               // число виджетов
    CGSize date;         // развёрнутая дата (1 и 2: три строки, 3: одна строка)
    CGSize weather;      // погода справа в строке даты (вариант 3)
    CGSize dateS;        // малая дата справа (три строки)
    int lng[COC_MAXW];   // 1 — виджет «длинный» (2 клетки в ширину); в варианте 2 игнорируется
    int slot[COC_MAXW];  // номер ячейки виджета (вариант 3: ряд*4+колонка, вариант 1: ряд); в варианте 2 игнорируется
} COCLayoutIn;

typedef struct {
    CGRect hours, mins;          // рамки видов цифр (с полями)
    CGRect date, weather, dateS; // подписи
    CGRect card[COC_MAXW];       // квадраты виджетов
    CGRect cell[COC_CELLS];      // рамки ячеек (варианты 1 и 3) — куда виджет можно поставить
    int ncell;
    CGFloat sq;                  // сторона квадрата
    CGFloat bottom;              // нижняя граница всего блока
} COCLayoutOut;

// ---- Сетка виджетов: малый = 1 клетка, длинный = 2 клетки в ширину -------------------
// Вариант 2 («компактные, виджеты сбоку») длинных виджетов не знает: всегда квадраты.
static inline int COCSpanOf(int style, int lng) { return (style != 2 && lng) ? 2 : 1; }

// Раскладка по клеткам слева направо, строка за строкой (не влезло — на новую строку).
// Возвращает число строк.
static int COCGridPlace(const int *span, int n, int cols, int *col, int *row) {
    int c = 0, r = 0;
    for (int i = 0; i < n; i++) {
        int s = span[i] > cols ? cols : span[i];
        if (c + s > cols) { c = 0; r++; }
        col[i] = c; row[i] = r;
        c += s;
    }
    return n ? r + 1 : 0;
}

// Сетка ячеек: вариант 3 — 4 колонки × 2 ряда, вариант 1 — одна колонка из 6 рядов.
// Для занятости ячеек длинный виджет в варианте 1 считается одной ячейкой (он лишь шире).
static inline int COCSlotCols(int style) { return style == 3 ? 4 : 1; }
static inline int COCSlotRows(int style) { return style == 3 ? 2 : (style == 1 ? 6 : 5); }

static void COCLayoutExpanded(const COCLayoutIn *in, COCLayoutOut *o) {
    CGRect R = in->R;
    CGFloat u = R.size.width;
    CGRect dr;
    memset(o, 0, sizeof(*o));

    if (in->style == 3) {
        // Строка «дата — погода», 0851 во всю ширину, виджеты под цифрами
        CGFloat rowH = MAX(in->date.height, in->weather.height);
        o->date = CGRectMake(R.origin.x, R.origin.y, in->date.width, in->date.height);
        o->weather = CGRectMake(CGRectGetMaxX(R) - in->weather.width, R.origin.y,
                                in->weather.width, in->weather.height);
        // Большие часы стоят по центру и растягиваются в обе стороны от него
        CGFloat dw = u * in->sx;
        dr = CGRectMake(CGRectGetMidX(R) - dw / 2, R.origin.y + rowH + 14,
                        dw, u * COCAspect(4, 1, COC_STRETCH_FULL) * in->sy);
        COCSplitBlock4(dr, &o->hours, &o->mins);
    } else if (in->style == 2) {
        // Компактное 0851 (~68% ширины), дата под цифрами, виджеты колонкой справа
        CGFloat bw = u * 0.68;
        dr = CGRectMake(R.origin.x, R.origin.y,
                        bw * in->sx, bw * COCAspect(4, 1, COC_STRETCH_COMPACT) * in->sy);
        COCSplitBlock4(dr, &o->hours, &o->mins);
    } else {
        // Вертикальные цифры слева (08 над 51), виджеты колонкой справа
        CGFloat bw = u * 0.36;
        CGFloat bh = bw * COCAspect(2, 2, COC_STRETCH_FULL);
        dr = CGRectMake(R.origin.x, R.origin.y, bw * in->sx, bh * in->sy);
        CGFloat lineH = dr.size.height * COC_CH / COCBlockH(2);
        CGFloat gap = dr.size.height * COC_LINEGAP / COCBlockH(2);
        o->hours = CGRectMake(dr.origin.x, dr.origin.y, dr.size.width, lineH);
        o->mins = CGRectMake(dr.origin.x, dr.origin.y + lineH + gap, dr.size.width, lineH);
    }
    if (in->style != 3) {
        o->date = CGRectMake(R.origin.x, CGRectGetMaxY(dr) + 12, in->date.width, in->date.height);
        o->weather = CGRectMake(CGRectGetMaxX(R), R.origin.y, 0, 0);
    }
    o->hours = COCPairFrame(o->hours);
    o->mins = COCPairFrame(o->mins);

    int nn = in->n < COC_MAXW ? in->n : COC_MAXW;
    int span[COC_MAXW];
    for (int i = 0; i < nn; i++) span[i] = COCSpanOf(in->style, in->lng[i]);

    if (in->style == 3) {
        // Сетка 4 колонки × 2 ряда ровно под цифрами (по ширине часов, но не шире экрана): малый — 1 клетка, длинный — 2
        // Ширина сетки = ширина самих часов (от края до края цифр), без ограничения шириной экрана
        CGFloat base = dr.size.width;
        CGFloat g0 = MAX(8, 0.045 * base);
        CGFloat sq = (base - 3 * g0) / 4 * MIN(in->ws, 1.0);
        if (sq < 8) sq = 8;
        CGFloat g = MAX(6, MIN((base - 4 * sq) / 3, 0.12 * base));
        o->sq = sq;
        CGFloat gx0 = CGRectGetMidX(dr) - (4 * sq + 3 * g) / 2;
        CGFloat y0 = CGRectGetMaxY(dr) + u * 0.07;
        CGFloat bottom = MAX(CGRectGetMaxY(dr), CGRectGetMaxY(o->date));
        o->ncell = 8;
        for (int c = 0; c < 8; c++)
            o->cell[c] = CGRectMake(gx0 + (c % 4) * (sq + g), y0 + (c / 4) * (sq + g), sq, sq);
        for (int i = 0; i < nn; i++) {
            int sl = in->slot[i];
            if (sl < 0 || sl > 7) sl = i < 8 ? i : 7;
            CGFloat w = span[i] * sq + (span[i] - 1) * g;
            CGFloat x = gx0 + (sl % 4) * (sq + g);
            CGFloat y = y0 + (sl / 4) * (sq + g);
            o->card[i] = CGRectMake(x, y, w, sq);
            bottom = MAX(bottom, y + sq);
        }
        for (int c = 0; c < 8; c++) bottom = MAX(bottom, CGRectGetMaxY(o->cell[c]));
        o->bottom = bottom;
        return;
    }

    CGFloat sq = 0.19 * u * in->ws;
    CGFloat colGap = MAX(8, sq * 0.18);
    o->sq = sq;
    CGFloat bottom = MAX(CGRectGetMaxY(dr), CGRectGetMaxY(o->date));
    for (int i = 0; i < nn; i++) {
        CGFloat w = sq;
        if (span[i] == 2) {
            // Вариант 1: длинный виджет тянется влево от правого края, но не заезжает на цифры
            w = 2 * sq + colGap;
            CGFloat avail = CGRectGetMaxX(R) - (CGRectGetMaxX(dr) + 12);
            if (w > avail) w = MAX(sq, avail);
        }
        int row = i;
        if (in->style == 1) { row = in->slot[i]; if (row < 0 || row > 5) row = i < 6 ? i : 5; }
        CGFloat x = CGRectGetMaxX(R) - w;
        CGFloat y = R.origin.y + row * (sq + colGap);
        o->card[i] = CGRectMake(x, y, w, sq);
        bottom = MAX(bottom, y + sq);
    }
    if (in->style == 1) {
        o->ncell = 6;
        for (int c = 0; c < 6; c++)
            o->cell[c] = CGRectMake(CGRectGetMaxX(R) - sq, R.origin.y + c * (sq + colGap), sq, sq);
        bottom = MAX(bottom, CGRectGetMaxY(o->cell[5]));
    }
    o->bottom = bottom;
}

static void COCLayoutCollapsed(const COCLayoutIn *in, COCLayoutOut *o, CGFloat sqExpanded) {
    CGRect R = in->R;
    CGFloat u = R.size.width;
    memset(o, 0, sizeof(*o));

    // Малые часы слева сверху, дата справа, виджеты рядом снизу — одинаково для всех вариантов
    CGFloat cw = u * 0.34 * in->k * in->smallK;
    // Вариант 3: малые часы по центру (как и большие), остальные варианты — слева
    CGFloat dx = (in->style == 3) ? CGRectGetMidX(R) - cw / 2 : R.origin.x;
    CGRect dr = CGRectMake(dx, R.origin.y, cw, cw * COCAspect(4, 1, COC_STRETCH_SMALL));
    COCSplitBlock4(dr, &o->hours, &o->mins);
    o->hours = COCPairFrame(o->hours);
    o->mins = COCPairFrame(o->mins);

    o->dateS = CGRectMake(CGRectGetMaxX(R) - in->dateS.width, R.origin.y - 2,
                          in->dateS.width, in->dateS.height);

    CGFloat sq = sqExpanded;
    int n = in->n < COC_MAXW ? in->n : COC_MAXW;

    if (in->style != 2) {
        // Варианты 1 и 3: та же сетка 4 колонки, малые и длинные виджеты, при нехватке — вторая строка
        // Порядок — по номеру ячейки (пустые ячейки сжимаются), укладка слева направо
        int ord[COC_MAXW], span[COC_MAXW], gc[COC_MAXW], gr[COC_MAXW];
        for (int i = 0; i < n; i++) ord[i] = i;
        for (int a = 1; a < n; a++) {
            int v = ord[a], b = a - 1;
            while (b >= 0 && in->slot[ord[b]] > in->slot[v]) { ord[b + 1] = ord[b]; b--; }
            ord[b + 1] = v;
        }
        for (int k = 0; k < n; k++) span[k] = COCSpanOf(in->style, in->lng[ord[k]]);
        if (4 * sq + 3 * 8 > u) sq = (u - 24) / 4;
        CGFloat g = MAX(8, MIN(16, (u - 4 * sq) / 3));
        o->sq = sq;
        COCGridPlace(span, n, 4, gc, gr);
        CGFloat y0 = CGRectGetMaxY(dr) + 20;
        CGFloat bottom = MAX(CGRectGetMaxY(dr), CGRectGetMaxY(o->dateS));
        // Вариант 3: каждый ряд виджетов центруется под часами; в остальных — слева, как раньше
        int rowCells[COC_MAXW];
        memset(rowCells, 0, sizeof(rowCells));
        for (int k = 0; k < n; k++) if (gr[k] < COC_MAXW) rowCells[gr[k]] += span[k];
        for (int k = 0; k < n; k++) {
            int i = ord[k];
            CGFloat w = span[k] * sq + (span[k] - 1) * g;
            CGFloat y = y0 + gr[k] * (sq + g);
            CGFloat x0 = R.origin.x;
            if (in->style == 3) {
                int rc = gr[k] < COC_MAXW ? rowCells[gr[k]] : 1;
                x0 = CGRectGetMidX(dr) - (rc * sq + (rc - 1) * g) / 2;
            }
            o->card[i] = CGRectMake(x0 + gc[k] * (sq + g), y, w, sq);
            bottom = MAX(bottom, y + sq);
        }
        o->bottom = bottom;
        return;
    }

    if (n > 0 && n * sq + (n - 1) * 8 > u) sq = (u - (n - 1) * 8) / n;
    o->sq = sq;
    CGFloat gapH = (n > 1) ? MIN(16, (u - n * sq) / (n - 1)) : 0;
    CGFloat y = CGRectGetMaxY(dr) + 20;
    CGFloat bottom = MAX(CGRectGetMaxY(dr), CGRectGetMaxY(o->dateS));
    for (int i = 0; i < n; i++) {
        o->card[i] = CGRectMake(R.origin.x + i * (sq + gapH), y, sq, sq);
        bottom = MAX(bottom, y + sq);
    }
    o->bottom = bottom;
}

// Обе раскладки сразу; подписи «стыкуются» центрами, чтобы переход выглядел как перетекание.
static void COCComputeLayout(const COCLayoutIn *in, COCLayoutOut *E, COCLayoutOut *C) {
    COCLayoutExpanded(in, E);
    COCLayoutCollapsed(in, C, E->sq);
    E->dateS = COCRectAroundCenter(in->dateS.width > 0 || in->dateS.height > 0
                                       ? in->dateS : in->date,
                                   COCCenter(E->date));
    C->date = COCRectAroundCenter(in->date, COCCenter(C->dateS));
    C->weather = COCRectAroundCenter(in->weather, COCCenter(C->dateS));
}

// Хореография: у каждого варианта свои окна прогресса. Для каждого элемента:
//   [w0, w1] — окно на общей шкале 0..1, внутри него отдельные окна для осей x и y.
// Так траектории получаются «Г-образными» и элементы не наезжают друг на друга.
typedef struct {
    CGFloat h0, h1, hx0, hx1, hy0, hy1;   // часы
    CGFloat m0, m1, mx0, mx1, my0, my1;   // минуты
    CGFloat c0, cs, cx0, cx1, cy0, cy1;   // карточки: окно [c0 + i*cs, 1]
    CGFloat dOut;                         // старая дата исчезает к dOut
    CGFloat dIn0;                         // малая дата проявляется с dIn0
} COCChoreo;

static const COCChoreo kChoreo[3] = {
    /* 1: вертикальные — часы сжимаются первыми, минуты уезжают вправо, а потом вверх на место */
    { 0.00, 0.60, 0.0, 1.0, 0.0, 1.0,
      0.18, 0.82, 0.0, 0.5, 0.4, 1.0,
      0.40, 0.05, 0.0, 1.0, 0.0, 1.0,
      0.30, 0.70 },
    /* 2: компактные — цифры уходят почти вместе, виджеты спускаются и подъезжают рядом */
    { 0.00, 0.62, 0.0, 1.0, 0.0, 1.0,
      0.04, 0.66, 0.0, 1.0, 0.0, 1.0,
      0.40, 0.05, 0.0, 1.0, 0.0, 1.0,
      0.38, 0.70 },
    /* 3: во всю ширину — цифры сжимаются вверх, строка даты перетекает вправо, ряд виджетов поднимается */
    { 0.00, 0.62, 0.0, 1.0, 0.0, 1.0,
      0.03, 0.66, 0.0, 1.0, 0.0, 1.0,
      0.25, 0.05, 0.5, 1.0, 0.0, 0.55,
      0.35, 0.55 },
};

typedef struct {
    CGRect hours, mins, date, weather, dateS;
    CGFloat dateA, weatherA, dateSA;
    CGRect card[COC_MAXW];
} COCFrame;

// Прогресс элемента по осям: окно [w0, w1] общей шкалы, внутри — окна оси x и оси y.
static void COCAxes(CGFloat p, CGFloat w0, CGFloat w1, CGFloat x0, CGFloat x1,
                    CGFloat y0, CGFloat y1, CGFloat *tx, CGFloat *ty) {
    CGFloat t = COCWin(p, w0, w1);
    *tx = COCSmooth(COCWin(t, x0, x1));
    *ty = COCSmooth(COCWin(t, y0, y1));
}

static void COCInterpolate(const COCLayoutOut *E, const COCLayoutOut *C, int style, int n,
                           CGFloat p, COCFrame *f) {
    const COCChoreo *c = &kChoreo[(style < 1 || style > 3) ? 0 : style - 1];
    CGFloat tx, ty;
    p = COCClamp01(p);
    memset(f, 0, sizeof(*f));

    COCAxes(p, c->h0, c->h1, c->hx0, c->hx1, c->hy0, c->hy1, &tx, &ty);
    f->hours = COCMixRect(E->hours, C->hours, tx, ty);
    COCAxes(p, c->m0, c->m1, c->mx0, c->mx1, c->my0, c->my1, &tx, &ty);
    f->mins = COCMixRect(E->mins, C->mins, tx, ty);

    CGFloat td = COCSmooth(COCWin(p, 0, 0.90));
    f->date = COCMixRect(E->date, C->date, td, td);
    f->weather = COCMixRect(E->weather, C->weather, td, td);
    f->dateA = 1 - COCWin(p, 0, c->dOut);
    f->weatherA = 1 - COCWin(p, 0, c->dOut * 0.85);

    CGFloat ts = COCSmooth(COCWin(p, 0.10, 1.0));
    f->dateS = COCMixRect(E->dateS, C->dateS, ts, ts);
    f->dateSA = COCSmooth(COCWin(p, c->dIn0, 1.0));

    for (int i = 0; i < n && i < COC_MAXW; i++) {
        COCAxes(p, MIN(c->c0 + i * c->cs, 0.9), 1.0, c->cx0, c->cx1, c->cy0, c->cy1, &tx, &ty);
        f->card[i] = COCMixRect(E->card[i], C->card[i], tx, ty);
    }
}

// Цель сжатия по геометрии списка: top — верх самой высокой видимой ячейки уведомления
// в координатах страницы, H — высота страницы, dist — путь, на котором часы сжимаются полностью.
// Нет ячеек → top = H или больше → 0; ячейка поднялась на dist и выше → 1.
static inline CGFloat COCCollapseTarget(CGFloat top, CGFloat H, CGFloat dist) {
    if (dist < 1) dist = 1;
    return COCClamp01((H - top) / dist);
}
// ===== COC-CORE-END =====


static void COCAddRing(CGMutablePathRef p, const COCPt *v, int n) {
    if (n < 3) return;
    CGPathMoveToPoint(p, NULL, v[0].x, v[0].y);
    for (int i = 1; i < n; i++) CGPathAddLineToPoint(p, NULL, v[i].x, v[i].y);
    CGPathCloseSubpath(p);
}

static CGPathRef COCGlyphPath(unichar ch) {
    static CGPathRef cache[10];
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (int d = 0; d < 10; d++) {
            int cnt = 0;
            const COCRing *rings = COCRingsFor((unichar)('0' + d), &cnt);
            CGMutablePathRef p = CGPathCreateMutable();
            for (int i = 0; i < cnt; i++) COCAddRing(p, rings[i].v, rings[i].n);
            cache[d] = p;
        }
    });
    return (ch >= '0' && ch <= '9') ? cache[ch - '0'] : NULL;
}


#pragma mark - Вид с двумя цифрами (CAShapeLayer: путь перестраивается только при смене размера/текста)

@interface COCDigitsView : UIView
@property (nonatomic, copy) NSString *text;               // две цифры, например "08"
@property (nonatomic, strong) UIColor *color;
@property (nonatomic, assign) CGFloat outlineAlpha;       // 0 — без контура
@property (nonatomic, assign) CGFloat bold;               // 0…1 — насколько цифры «утолщены» (шрифт тот же)
@property (nonatomic, assign) CGFloat widthScale;         // 0.6…1.4 — ширина самих цифр (ячейки не двигаются), 1 = как раньше
@end

@implementation COCDigitsView {
    CAShapeLayer *_shape;   // заливка + такая же по цвету обводка (утолщение)
    CAShapeLayer *_edge;    // тонкий светлый контур снаружи утолщённой формы
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
        _color = [UIColor whiteColor];
        _outlineAlpha = 0.38;
        _widthScale = 1.0;
        _edge = [CAShapeLayer layer];
        _edge.fillRule = kCAFillRuleEvenOdd;
        _edge.lineJoin = kCALineJoinRound;
        _edge.contentsScale = UIScreen.mainScreen.scale;
        [self.layer addSublayer:_edge];
        _shape = [CAShapeLayer layer];
        _shape.fillRule = kCAFillRuleEvenOdd;
        _shape.lineJoin = kCALineJoinRound;
        _shape.contentsScale = UIScreen.mainScreen.scale;
        [self.layer addSublayer:_shape];
        [self applyStyle];
    }
    return self;
}

- (void)applyStyle {
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _shape.fillColor = _color.CGColor;
    _shape.strokeColor = _bold > 0.001 ? _color.CGColor : NULL;
    _edge.fillColor = NULL;
    _edge.strokeColor = _outlineAlpha > 0.001 ? [UIColor colorWithWhite:1 alpha:_outlineAlpha].CGColor : NULL;
    [CATransaction commit];
}

- (void)setText:(NSString *)text {
    if ([_text isEqualToString:text]) return;
    _text = [text copy];
    [self setNeedsLayout];
}
- (void)setColor:(UIColor *)c { _color = c; [self applyStyle]; }
- (void)setOutlineAlpha:(CGFloat)a { _outlineAlpha = a; [self applyStyle]; }
- (void)setWidthScale:(CGFloat)w {
    w = MAX(0.5, MIN(1.5, w));
    if (fabs(w - _widthScale) < 0.001) return;
    _widthScale = w;
    [self setNeedsLayout];
}

- (void)setBold:(CGFloat)b {
    b = MAX(0, MIN(1, b));
    if (fabs(b - _bold) < 0.001) return;
    _bold = b;
    [self applyStyle];
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect B = self.bounds;
    NSUInteger m = _text.length;

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _shape.frame = B;
    _edge.frame = B;
    if (m == 0 || B.size.width < 1 || B.size.height < 1) {
        _shape.path = NULL;
        _edge.path = NULL;
    } else {
        // Нативные единицы -> точки вида (вместе с полями под выступающие части глифов)
        CGFloat sx = B.size.width / (COCBlockW(m) + 2 * COC_PADX);
        CGFloat sy = B.size.height / (COC_CH + 2 * COC_PADY);
        CGMutablePathRef mp = CGPathCreateMutable();
        for (NSUInteger j = 0; j < m; j++) {
            CGPathRef gp = COCGlyphPath([_text characterAtIndex:j]);
            if (!gp) continue;
            CGFloat wsc = _widthScale > 0.01 ? _widthScale : 1.0;
            // Ширина цифры меняется вокруг центра её ячейки — шаг между цифрами остаётся прежним
            CGAffineTransform t = CGAffineTransformMake(sx * wsc, 0, 0, sy,
                (COC_PADX + j * COC_PITCH + COC_BW * 0.5 * (1.0 - wsc)) * sx, COC_PADY * sy);
            CGPathAddPath(mp, &t, gp);
        }
        _shape.path = mp;
        _edge.path = mp;
        // Утолщение: обводка того же цвета (по ~1,8 pt на крупных часах при 45%); контур — кольцо снаружи
        CGFloat boldW = _bold * COC_CH * sy * 0.012;
        CGFloat ow = MAX(0.7, COC_CH * sy * 0.0016);
        _shape.lineWidth = MAX(boldW, 0.01);
        _edge.lineWidth = boldW + 2 * ow;
        CGPathRelease(mp);
    }
    [CATransaction commit];
}

@end

#pragma mark - Карточка виджета (квадрат или «длинная», прозрачная заливка без размытия)

@interface COCWidgetCard : UIView
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *valueLabel;
@property (nonatomic, strong) UILabel *titleLabel;   // справа от иконки, видно только в длинном виде
@property (nonatomic, strong) UILabel *subLabel;     // справа внизу, видно только в длинном виде
@property (nonatomic, copy) NSString *symbol;
@property (nonatomic, assign) CGFloat fillAlpha;
- (void)setFillWhite:(CGFloat)white alpha:(CGFloat)alpha;
- (void)setSymbol:(NSString *)symbol value:(NSString *)value title:(NSString *)title sub:(NSString *)sub;
@end

@implementation COCWidgetCard {
    CGFloat _lastS;
    NSString *_shownSymbol;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.clipsToBounds = YES;
        self.userInteractionEnabled = NO;

        _iconView = [[UIImageView alloc] init];
        _iconView.tintColor = [UIColor whiteColor];
        _iconView.contentMode = UIViewContentModeTopLeft;
        [self addSubview:_iconView];

        _valueLabel = [[UILabel alloc] init];
        _valueLabel.textColor = [UIColor whiteColor];
        _valueLabel.adjustsFontSizeToFitWidth = YES;
        _valueLabel.minimumScaleFactor = 0.5;
        [self addSubview:_valueLabel];

        _titleLabel = [[UILabel alloc] init];
        _titleLabel.textColor = [UIColor colorWithWhite:1 alpha:0.78];
        _titleLabel.adjustsFontSizeToFitWidth = YES;
        _titleLabel.minimumScaleFactor = 0.6;
        _titleLabel.alpha = 0;
        [self addSubview:_titleLabel];

        _subLabel = [[UILabel alloc] init];
        _subLabel.textColor = [UIColor colorWithWhite:1 alpha:0.78];
        _subLabel.textAlignment = NSTextAlignmentRight;
        _subLabel.numberOfLines = 2;
        _subLabel.adjustsFontSizeToFitWidth = YES;
        _subLabel.minimumScaleFactor = 0.6;
        _subLabel.alpha = 0;
        [self addSubview:_subLabel];

        self.fillAlpha = 0.1;
    }
    return self;
}

// Просто полупрозрачная белая заливка — обои видны сквозь карточку, как на референсе
- (void)setFillAlpha:(CGFloat)fillAlpha {
    _fillAlpha = fillAlpha;
    self.backgroundColor = [UIColor colorWithWhite:1 alpha:fillAlpha];
}

// Подложка: серый тон (0 — чёрный … 1 — белый) с заданной плотностью. Тёмная и плотная — читаемее стекла.
- (void)setFillWhite:(CGFloat)white alpha:(CGFloat)alpha {
    _fillAlpha = alpha;
    self.backgroundColor = [UIColor colorWithWhite:white alpha:alpha];
}

- (void)setSymbol:(NSString *)symbol value:(NSString *)value title:(NSString *)title sub:(NSString *)sub {
    if ([_symbol isEqualToString:symbol] && [_valueLabel.text isEqualToString:value] &&
        [_titleLabel.text isEqualToString:title] && [_subLabel.text isEqualToString:sub]) return;
    _symbol = [symbol copy];
    _valueLabel.text = value;
    _titleLabel.text = title;
    _subLabel.text = sub;
    _iconView.image = nil;
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    CGFloat s = MIN(w, h);                    // размеры считаем от стороны квадрата
    CGFloat pad = s * 0.17;

    // Иконка и шрифты зависят только от высоты — не пересоздаём, пока размер не изменился
    if (!_iconView.image || fabs(s - _lastS) > 0.5) {
        _lastS = s;
        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:s * 0.30 weight:UIImageSymbolWeightMedium];
        UIImage *img = _symbol ? [UIImage systemImageNamed:_symbol withConfiguration:cfg] : nil;
        if (!img && [_symbol hasPrefix:@"moonphase"]) img = [UIImage systemImageNamed:@"moon.fill" withConfiguration:cfg];
        _iconView.image = img;
        _valueLabel.font = COCRounded(s * 0.24, UIFontWeightSemibold);
        _titleLabel.font = COCRounded(s * 0.15, UIFontWeightMedium);
        _subLabel.font = COCRounded(s * 0.15, UIFontWeightMedium);
    }

    // 0 — квадрат, 1 — длинная; плавно, пока карточка тянется
    CGFloat wide = COCClamp01((w / MAX(h, 1) - 1.25) / 0.5);
    CGFloat inner = w - pad * 2;
    CGFloat iconW = s * 0.36;
    _iconView.frame = CGRectMake(pad, pad, MIN(iconW, inner), s * 0.36);
    CGFloat vw = wide > 0.01 ? inner * 0.46 : inner;
    _valueLabel.frame = CGRectMake(pad, h - pad - s * 0.30, MAX(vw, 10), s * 0.30);

    CGFloat tx = pad + iconW + s * 0.06;
    _titleLabel.frame = CGRectMake(tx, pad + s * 0.02, MAX(w - pad - tx, 10), s * 0.20);
    CGFloat sx = pad + inner * 0.48;
    _subLabel.frame = CGRectMake(sx, h - pad - s * 0.34, MAX(w - pad - sx, 10), s * 0.34);
    _titleLabel.alpha = wide;
    _subLabel.alpha = wide;
}

@end


#pragma mark - Погода (open-meteo, без ключа)

static BOOL COCWValid = NO;
static double COCWTemp = 0;
static int COCWCode = 0;
static NSDate *COCWFetched = nil;
static BOOL COCWBusy = NO;
static NSString *COCWGeoCity = nil;
static double COCWLat = 0, COCWLon = 0;
static double COCWMin = 0, COCWMax = 0;
static BOOL COCWDaily = NO;
static NSDate *COCWSunrise = nil, *COCWSunset = nil, *COCWSunriseNext = nil;
static NSInteger COCWOffset = 0;                 // смещение часового пояса места, секунды

static NSString *COCWeatherSymbol(int c) {
    if (c == 0) return @"sun.max.fill";
    if (c == 1 || c == 2) return @"cloud.sun.fill";
    if (c == 3) return @"cloud.fill";
    if (c == 45 || c == 48) return @"cloud.fog.fill";
    if (c >= 51 && c <= 57) return @"cloud.drizzle.fill";
    if (c >= 61 && c <= 67) return @"cloud.rain.fill";
    if ((c >= 71 && c <= 77) || c == 85 || c == 86) return @"cloud.snow.fill";
    if (c >= 80 && c <= 82) return @"cloud.heavyrain.fill";
    if (c >= 95) return @"cloud.bolt.rain.fill";
    return @"cloud.fill";
}

// Описание погоды по коду WMO (для длинного виджета)
static NSString *COCWeatherText(int c) {
    if (c == 0) return @"Ясно";
    if (c == 1) return @"Малооблачно";
    if (c == 2) return @"Облачно";
    if (c == 3) return @"Пасмурно";
    if (c == 45 || c == 48) return @"Туман";
    if (c >= 51 && c <= 57) return @"Морось";
    if (c >= 61 && c <= 67) return @"Дождь";
    if ((c >= 71 && c <= 77) || c == 85 || c == 86) return @"Снег";
    if (c >= 80 && c <= 82) return @"Ливень";
    if (c >= 95) return @"Гроза";
    return @"Облачно";
}

// "2026-11-27T07:12" в часовом поясе места -> NSDate
static NSDate *COCParseLocal(id str, NSInteger offset) {
    if (![str isKindOfClass:[NSString class]]) return nil;
    static NSDateFormatter *f = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        f = [[NSDateFormatter alloc] init];
        f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        f.dateFormat = @"yyyy-MM-dd'T'HH:mm";
    });
    f.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:offset];
    return [f dateFromString:str];
}

static void COCWeatherRefresh(NSString *city) {
    if (city.length == 0 || COCWBusy) return;
    if (COCWFetched && -[COCWFetched timeIntervalSinceNow] < 1200 &&
        [city isEqualToString:COCWGeoCity]) return;
    COCWBusy = YES;

    void (^finish)(BOOL, double, int, double, double) =
        ^(BOOL ok, double t, int code, double lat, double lon) {
            dispatch_async(dispatch_get_main_queue(), ^{
                COCWBusy = NO;
                if (ok) {
                    COCWValid = YES; COCWTemp = t; COCWCode = code;
                    COCWLat = lat; COCWLon = lon; COCWGeoCity = city;
                    COCWFetched = [NSDate date];
                } else {
                    COCWFetched = [NSDate dateWithTimeIntervalSinceNow:-1000]; // повтор через ~3 мин
                }
                [[NSNotificationCenter defaultCenter] postNotificationName:COCWeatherUpdated object:nil];
            });
        };

    void (^forecast)(double, double) = ^(double lat, double lon) {
        NSString *u = [NSString stringWithFormat:
            @"https://api.open-meteo.com/v1/forecast?latitude=%.4f&longitude=%.4f"
            @"&current=temperature_2m,weather_code"
            @"&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset&forecast_days=2&timezone=auto",
            lat, lon];
        NSURLSessionDataTask *t = [[NSURLSession sharedSession] dataTaskWithURL:[NSURL URLWithString:u]
            completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
                NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
                NSDictionary *cur = [j isKindOfClass:[NSDictionary class]] ? j[@"current"] : nil;
                if ([cur isKindOfClass:[NSDictionary class]] && cur[@"temperature_2m"]) {
                    // Дневные данные: мин/макс, восход и закат (если сервис их не вернул — виджеты покажут «—»)
                    NSDictionary *dl = [j[@"daily"] isKindOfClass:[NSDictionary class]] ? j[@"daily"] : nil;
                    NSInteger off = [j[@"utc_offset_seconds"] respondsToSelector:@selector(integerValue)]
                                        ? [j[@"utc_offset_seconds"] integerValue] : 0;
                    NSArray *mx = [dl[@"temperature_2m_max"] isKindOfClass:[NSArray class]] ? dl[@"temperature_2m_max"] : nil;
                    NSArray *mn = [dl[@"temperature_2m_min"] isKindOfClass:[NSArray class]] ? dl[@"temperature_2m_min"] : nil;
                    NSArray *sr = [dl[@"sunrise"] isKindOfClass:[NSArray class]] ? dl[@"sunrise"] : nil;
                    NSArray *ss = [dl[@"sunset"] isKindOfClass:[NSArray class]] ? dl[@"sunset"] : nil;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        COCWDaily = (mx.count > 0 && mn.count > 0 && [mx[0] isKindOfClass:[NSNumber class]]
                                     && [mn[0] isKindOfClass:[NSNumber class]]);
                        if (COCWDaily) { COCWMax = [mx[0] doubleValue]; COCWMin = [mn[0] doubleValue]; }
                        COCWOffset = off;
                        COCWSunrise = sr.count > 0 ? COCParseLocal(sr[0], off) : nil;
                        COCWSunset = ss.count > 0 ? COCParseLocal(ss[0], off) : nil;
                        COCWSunriseNext = sr.count > 1 ? COCParseLocal(sr[1], off) : nil;
                    });
                    finish(YES, [cur[@"temperature_2m"] doubleValue], [cur[@"weather_code"] intValue], lat, lon);
                } else {
                    finish(NO, 0, 0, 0, 0);
                }
            }];
        [t resume];
    };

    if ([city isEqualToString:COCWGeoCity] && (COCWLat != 0 || COCWLon != 0)) {
        forecast(COCWLat, COCWLon);
        return;
    }

    NSString *enc = [city stringByAddingPercentEncodingWithAllowedCharacters:
                        [NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *g = [NSString stringWithFormat:
        @"https://geocoding-api.open-meteo.com/v1/search?name=%@&count=1", enc];
    NSURLSessionDataTask *gt = [[NSURLSession sharedSession] dataTaskWithURL:[NSURL URLWithString:g]
        completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
            NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            NSArray *res = [j isKindOfClass:[NSDictionary class]] ? j[@"results"] : nil;
            NSDictionary *first = ([res isKindOfClass:[NSArray class]] && res.count) ? res[0] : nil;
            if ([first isKindOfClass:[NSDictionary class]] && first[@"latitude"]) {
                forecast([first[@"latitude"] doubleValue], [first[@"longitude"] doubleValue]);
            } else {
                finish(NO, 0, 0, 0, 0);
            }
        }];
    [gt resume];
}

#pragma mark - Ближайший будильник (MobileTimer, с защитой от отсутствия API)

static NSDate *COCNextAlarmDate(void) {
    static id mgr = nil;
    static dispatch_once_t once;
    static NSDate *cached = nil, *checked = nil;
    dispatch_once(&once, ^{
        dlopen("/System/Library/PrivateFrameworks/MobileTimer.framework/MobileTimer", RTLD_LAZY);
        Class c = NSClassFromString(@"MTAlarmManager");
        if (c) mgr = [[c alloc] init];
    });
    if (!mgr) return nil;
    if (checked && -[checked timeIntervalSinceNow] < 30) return cached;
    checked = [NSDate date];
    cached = nil;
    @try {
        SEL s = NSSelectorFromString(@"nextAlarmSync");
        if ([mgr respondsToSelector:s]) {
            id alarm = ((id (*)(id, SEL))objc_msgSend)(mgr, s);
            if (alarm) {
                if ([alarm respondsToSelector:NSSelectorFromString(@"nextFireDate")]) {
                    cached = [alarm valueForKey:@"nextFireDate"];
                }
                if (!cached && [alarm respondsToSelector:NSSelectorFromString(@"hour")] &&
                    [alarm respondsToSelector:NSSelectorFromString(@"minute")]) {
                    NSInteger hh = [[alarm valueForKey:@"hour"] integerValue];
                    NSInteger mm = [[alarm valueForKey:@"minute"] integerValue];
                    cached = [[NSCalendar currentCalendar] nextDateAfterDate:[NSDate date]
                                                               matchingHour:hh minute:mm second:0
                                                                    options:NSCalendarMatchNextTime];
                }
            }
        }
    } @catch (NSException *e) {
        cached = nil;
    }
    return cached;
}

#pragma mark - Часы

typedef NS_ENUM(NSInteger, COCWidgetType) {
    COCWidgetAlarm = 0,
    COCWidgetWeather,
    COCWidgetBattery,
    COCWidgetDate,
    COCWidgetText,
    COCWidgetStorage,     // 5 свободная память
    COCWidgetSun,         // 6 восход / закат
    COCWidgetMoon,        // 7 фаза луны
    COCWidgetWorld,       // 8 мировое время
    COCWidgetCountdown,   // 9 обратный отсчёт
    COCWidgetYear,        // 10 прогресс года
};

// Фаза луны: возраст в сутках (0…29.53), освещённость 0…1, номер фазы 0…7
static void COCMoon(NSDate *d, double *age, double *illum, int *phase) {
    const double syn = 29.530588853;
    double days = [d timeIntervalSince1970] / 86400.0 - 10957.2597;   // от новолуния 2000-01-06 18:14 UTC
    double a = fmod(days, syn);
    if (a < 0) a += syn;
    *age = a;
    *illum = (1 - cos(2 * M_PI * a / syn)) / 2;
    *phase = (int)floor(a / syn * 8 + 0.5) % 8;
}

static NSString *COCMoonSymbol(int ph) {
    static NSString *names[8] = { @"moonphase.new.moon", @"moonphase.waxing.crescent", @"moonphase.first.quarter",
                                  @"moonphase.waxing.gibbous", @"moonphase.full.moon", @"moonphase.waning.gibbous",
                                  @"moonphase.last.quarter", @"moonphase.waning.crescent" };
    return names[ph & 7];
}

static NSString *COCMoonName(int ph) {
    static NSString *names[8] = { @"Новолуние", @"Растущий серп", @"Первая четверть", @"Растущая луна",
                                  @"Полнолуние", @"Убывающая луна", @"Последняя четверть", @"Убывающий серп" };
    return names[ph & 7];
}

static UIColor *COCRGB(CGFloat r, CGFloat g, CGFloat b) {
    return [UIColor colorWithRed:r green:g blue:b alpha:1];
}

static UIColor *COCMixWhite(UIColor *c, CGFloat k) {
    CGFloat r = 1, g = 1, b = 1, a = 1;
    [c getRed:&r green:&g blue:&b alpha:&a];
    return COCRGB(r + (1 - r) * k, g + (1 - g) * k, b + (1 - b) * k);
}

// Средний цвет обоев экрана блокировки (приватный API SpringBoard; может быть недоступен)
static UIColor *COCWallpaperAverage(void) {
    static UIColor *cached = nil;
    static NSDate *when = nil;
    if (when && -[when timeIntervalSinceNow] < 20) return cached;
    UIColor *c = nil;
    @try {
        Class k = NSClassFromString(@"SBWallpaperController");
        SEL sh = NSSelectorFromString(@"sharedInstance");
        if (k && [k respondsToSelector:sh]) {
            id inst = ((id (*)(id, SEL))objc_msgSend)(k, sh);
            SEL av = NSSelectorFromString(@"averageColorForVariant:");
            if (inst && [inst respondsToSelector:av]) {
                id r = ((id (*)(id, SEL, long long))objc_msgSend)(inst, av, 0);   // 0 = экран блокировки
                if ([r isKindOfClass:[UIColor class]]) c = r;
            }
        }
    } @catch (NSException *e) {
        c = nil;
    }
    cached = c;
    when = [NSDate date];
    return c;
}

// Плоские цвета без градиентов: hour — левая часть (чуть светлее), minute — правая.
// Индексы: 0 — как на референсе 1, 1 — светлый как на референсе 2, 2..7 — пастель, 8 — под обои.
static void COCClockColors(NSInteger idx, BOOL duo, UIColor **hour, UIColor **minute) {
    UIColor *h = nil, *m = nil;
    switch (idx) {
        case 0:
            h = COCRGB(0.76, 0.65, 0.66);
            m = COCRGB(0.67, 0.58, 0.63);
            break;
        case 1:
            h = COCRGB(0.98, 0.97, 0.96);
            m = COCRGB(0.90, 0.89, 0.88);
            break;
        case 2: m = COCRGB(0.82, 0.79, 0.97); break;   // лавандовый
        case 3: m = COCRGB(0.70, 0.80, 0.97); break;   // голубой
        case 4: m = COCRGB(0.66, 0.86, 0.96); break;   // бирюзовый
        case 5: m = COCRGB(0.84, 0.70, 0.97); break;   // сиреневый
        case 6: m = COCRGB(0.97, 0.70, 0.68); break;   // розовый
        case 7: m = COCRGB(0.97, 0.82, 0.68); break;   // персиковый
        case 8: {
            UIColor *w = COCWallpaperAverage();
            CGFloat hu = 0, sa = 0, br = 0, al = 1;
            if (w && [w getHue:&hu saturation:&sa brightness:&br alpha:&al]) {
                BOOL lightWall = br > 0.78;
                CGFloat sat = MIN(sa * 0.9, 0.34);
                m = [UIColor colorWithHue:hu saturation:sat brightness:(lightWall ? 0.28 : 0.86) alpha:1];
                h = [UIColor colorWithHue:hu saturation:MAX(sat - 0.08, 0)
                               brightness:(lightWall ? 0.20 : 0.96) alpha:1];
            } else {
                h = COCRGB(0.76, 0.65, 0.66);
                m = COCRGB(0.67, 0.58, 0.63);
            }
            break;
        }
        default:
            h = COCRGB(0.76, 0.65, 0.66);
            m = COCRGB(0.67, 0.58, 0.63);
            break;
    }
    if (!h) h = COCMixWhite(m, 0.16);
    if (!duo) h = m;
    *hour = h;
    *minute = m;
}


#pragma mark - Эффект глубины: картинка обоев и маска переднего плана (экспериментально)

static id COCKV(id obj, NSString *key);

// Ищем картинку внутри вида обоев: свойства, UIImageView, содержимое слоёв
static UIImage *COCImageInView(UIView *v, int depth) {
    if (!v || depth > 6) return nil;
    for (NSString *k in @[ @"wallpaperImage", @"image", @"_image", @"currentImage" ]) {
        id r = COCKV(v, k);
        if ([r isKindOfClass:[UIImage class]]) return r;
    }
    if ([v isKindOfClass:[UIImageView class]] && ((UIImageView *)v).image) return ((UIImageView *)v).image;
    id c = v.layer.contents;
    if (c && CFGetTypeID((__bridge CFTypeRef)c) == CGImageGetTypeID())
        return [UIImage imageWithCGImage:(__bridge CGImageRef)c];
    for (UIView *s in v.subviews) {
        UIImage *i = COCImageInView(s, depth + 1);
        if (i) return i;
    }
    return nil;
}

// 1) файл wallpaper.jpg/png, который положил пользователь; 2) вид обоев в SpringBoard (если отдаёт картинку)
static UIImage *COCDepthWallpaper(void) {
    NSFileManager *fm = [NSFileManager defaultManager];
    for (NSString *d in @[ @"/var/jb/var/mobile/Library/ColorOSClock", @"/var/mobile/Library/ColorOSClock" ]) {
        for (NSString *n in @[ @"wallpaper.jpg", @"wallpaper.jpeg", @"wallpaper.png", @"wallpaper.heic" ]) {
            NSString *f = [d stringByAppendingPathComponent:n];
            if ([fm fileExistsAtPath:f]) {
                UIImage *i = [UIImage imageWithContentsOfFile:f];
                if (i) return i;
            }
        }
    }
    @try {
        Class k = NSClassFromString(@"SBWallpaperController");
        SEL sh = NSSelectorFromString(@"sharedInstance");
        if (k && [k respondsToSelector:sh]) {
            id inst = ((id (*)(id, SEL))objc_msgSend)(k, sh);
            for (NSString *sn in @[ @"_wallpaperViewForVariant:", @"wallpaperViewForVariant:" ]) {
                SEL sel = NSSelectorFromString(sn);
                if (inst && [inst respondsToSelector:sel]) {
                    id v = ((id (*)(id, SEL, long long))objc_msgSend)(inst, sel, 0);   // 0 = экран блокировки
                    if ([v isKindOfClass:[UIView class]]) {
                        UIImage *i = COCImageInView(v, 0);
                        if (i) return i;
                    }
                }
            }
        }
    } @catch (NSException *e) {}
    return nil;
}

// Уменьшенная копия (длинная сторона не больше m) — для Vision и для отпечатка
static UIImage *COCScaledImage(UIImage *img, CGFloat m) {
    CGSize s = img.size;
    if (s.width < 1 || s.height < 1) return nil;
    CGFloat sc = MIN(1.0, m / MAX(s.width, s.height));
    CGSize ns = CGSizeMake(MAX(1, floor(s.width * sc)), MAX(1, floor(s.height * sc)));
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
    fmt.scale = 1;
    fmt.opaque = YES;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:ns format:fmt];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *c) { [img drawInRect:CGRectMake(0, 0, ns.width, ns.height)]; }];
}

// Отпечаток картинки: размер + хэш 16×16 пикселей — по нему понимаем, что обои сменились
static NSString *COCImageSig(UIImage *img) {
    UIImage *t = COCScaledImage(img, 16);
    CGImageRef cg = t.CGImage;
    if (!cg) return @"none";
    size_t w = CGImageGetWidth(cg), h = CGImageGetHeight(cg);
    NSMutableData *d = [NSMutableData dataWithLength:w * h * 4];
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(d.mutableBytes, w, h, 8, w * 4, cs, kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(cs);
    if (ctx) { CGContextDrawImage(ctx, CGRectMake(0, 0, w, h), cg); CGContextRelease(ctx); }
    return [NSString stringWithFormat:@"%.0fx%.0f-%lx", img.size.width, img.size.height, (unsigned long)d.hash];
}

// Прогон через Vision: iOS 17+ — маска главного объекта (VNGenerateForegroundInstanceMaskRequest);
// iOS 15–16 — только люди (VNGeneratePersonSegmentationRequest). Всё через рантайм: сборка не зависит от версии SDK.
// Результат: RGBA-картинка, где альфа = 1 − «передний план» (для CALayer.mask над цифрами), +1 или NULL.
static CGImageRef COCDepthMaskFor(UIImage *img) {
    @try {
        UIImage *small = COCScaledImage(img, 1024);
        if (!small.CGImage) return NULL;
        [[NSBundle bundleWithPath:@"/System/Library/Frameworks/Vision.framework"] load];
        Class hCls = NSClassFromString(@"VNImageRequestHandler");
        if (!hCls) return NULL;
        id handler = ((id (*)(id, SEL, CGImageRef, id))objc_msgSend)([hCls alloc], NSSelectorFromString(@"initWithCGImage:options:"),
                                                                    small.CGImage, @{});
        NSError *err = nil;
        CVPixelBufferRef buf = NULL;

        Class fgCls = NSClassFromString(@"VNGenerateForegroundInstanceMaskRequest");
        if (fgCls) {
            id req = [[fgCls alloc] init];
            BOOL ok = ((BOOL (*)(id, SEL, id, NSError **))objc_msgSend)(handler, NSSelectorFromString(@"performRequests:error:"),
                                                                       @[ req ], &err);
            id obs = ok ? [[req valueForKey:@"results"] firstObject] : nil;
            if (obs) {
                id all = [obs valueForKey:@"allInstances"];
                buf = ((CVPixelBufferRef (*)(id, SEL, id, id, NSError **))objc_msgSend)(
                    obs, NSSelectorFromString(@"generateScaledMaskForImageForInstances:fromRequestHandler:error:"), all, handler, &err);
            }
        }
        if (!buf) {
            Class pCls = NSClassFromString(@"VNGeneratePersonSegmentationRequest");
            if (pCls) {
                id req = [[pCls alloc] init];
                [req setValue:@1 forKey:@"qualityLevel"];             // balanced
                BOOL ok = ((BOOL (*)(id, SEL, id, NSError **))objc_msgSend)(handler, NSSelectorFromString(@"performRequests:error:"),
                                                                           @[ req ], &err);
                id obs = ok ? [[req valueForKey:@"results"] firstObject] : nil;
                if (obs) {
                    CVPixelBufferRef pb = ((CVPixelBufferRef (*)(id, SEL))objc_msgSend)(obs, NSSelectorFromString(@"pixelBuffer"));
                    if (pb) buf = CVPixelBufferRetain(pb);
                }
            }
        }
        if (!buf) return NULL;

        CVPixelBufferLockBaseAddress(buf, kCVPixelBufferLock_ReadOnly);
        size_t w = CVPixelBufferGetWidth(buf), h = CVPixelBufferGetHeight(buf), bpr = CVPixelBufferGetBytesPerRow(buf);
        OSType fmt = CVPixelBufferGetPixelFormatType(buf);
        const uint8_t *base = CVPixelBufferGetBaseAddress(buf);
        CGImageRef out = NULL;
        if (base && w > 0 && h > 0 && (fmt == kCVPixelFormatType_OneComponent8 || fmt == kCVPixelFormatType_OneComponent32Float)) {
            NSMutableData *px = [NSMutableData dataWithLength:w * h * 4];
            uint8_t *o = px.mutableBytes;
            for (size_t y = 0; y < h; y++) {
                const uint8_t *row = base + y * bpr;
                for (size_t x = 0; x < w; x++) {
                    float v = (fmt == kCVPixelFormatType_OneComponent8) ? row[x] / 255.0f : ((const float *)row)[x];
                    v = v < 0 ? 0 : (v > 1 ? 1 : v);
                    uint8_t a = (uint8_t)lroundf((1.0f - v) * 255.0f);   // где объект — прозрачно: цифры скрыты
                    uint8_t *q = o + (y * w + x) * 4;
                    q[0] = a; q[1] = a; q[2] = a; q[3] = a;              // premultiplied: чёрный/белый не важен, важна альфа
                }
            }
            CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
            CGContextRef ctx = CGBitmapContextCreate(o, w, h, 8, w * 4, cs, kCGImageAlphaPremultipliedLast);
            CGColorSpaceRelease(cs);
            if (ctx) { out = CGBitmapContextCreateImage(ctx); CGContextRelease(ctx); }
        }
        CVPixelBufferUnlockBaseAddress(buf, kCVPixelBufferLock_ReadOnly);
        CVPixelBufferRelease(buf);
        return out;
    } @catch (NSException *e) {
        return NULL;
    }
}

#pragma mark - Слежение за уведомлениями (геометрия ячеек на экране)

static __weak UIView *COCListHint;   // вид списка уведомлений (подсказка из Tweak.xm)
static __weak id COCListVC;           // CSCombinedListViewController
static __weak id COCCoverSheetVC;    // CSCoverSheetViewController (нужен, чтобы не гасить экран в редакторе)

// Безопасное чтение приватных свойств через KVC
static id COCKV(id obj, NSString *key) {
    if (!obj) return nil;
    @try { return [obj valueForKey:key]; } @catch (NSException *e) { return nil; }
}

static BOOL COCIsNotifCell(UIView *v) {
    static Class cellCls;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cellCls = NSClassFromString(@"NCNotificationListCell"); });
    if (cellCls && [v isKindOfClass:cellCls]) return YES;
    const char *n = object_getClassName(v);
    return n && strstr(n, "NotificationListCell") != NULL;
}

// Где ячейка на самом деле находится сейчас (по presentationLayer — виден и ход анимаций UIKit,
// и палец, ведущий список). Координаты — в системе root.
static BOOL COCPresentedRect(UIView *v, CALayer *root, CGRect *out, CGFloat *alpha) {
    CALayer *l = v.layer;
    CGRect b0 = (l.presentationLayer ?: l).bounds;
    CGPoint pts[4] = {
        CGPointMake(CGRectGetMinX(b0), CGRectGetMinY(b0)), CGPointMake(CGRectGetMaxX(b0), CGRectGetMinY(b0)),
        CGPointMake(CGRectGetMinX(b0), CGRectGetMaxY(b0)), CGPointMake(CGRectGetMaxX(b0), CGRectGetMaxY(b0)) };
    CGFloat a = 1;
    int guard = 0;
    while (l && l != root && guard++ < 48) {
        CALayer *pl = l.presentationLayer ?: l;
        if (pl.hidden) return NO;
        a *= pl.opacity;
        CGRect b = pl.bounds;
        CGPoint pos = pl.position, an = pl.anchorPoint;
        CGAffineTransform t = CATransform3DGetAffineTransform(pl.transform);
        CGFloat ox = b.origin.x + an.x * b.size.width, oy = b.origin.y + an.y * b.size.height;
        for (int i = 0; i < 4; i++) {
            CGPoint q = CGPointApplyAffineTransform(CGPointMake(pts[i].x - ox, pts[i].y - oy), t);
            pts[i] = CGPointMake(pos.x + q.x, pos.y + q.y);
        }
        l = l.superlayer;
    }
    CGFloat x0 = pts[0].x, x1 = pts[0].x, y0 = pts[0].y, y1 = pts[0].y;
    for (int i = 1; i < 4; i++) {
        x0 = MIN(x0, pts[i].x); x1 = MAX(x1, pts[i].x);
        y0 = MIN(y0, pts[i].y); y1 = MAX(y1, pts[i].y);
    }
    if (!isfinite(x0 + x1 + y0 + y1)) return NO;
    *out = CGRectMake(x0, y0, x1 - x0, y1 - y0);
    *alpha = a;
    return YES;
}

// Собирает ячейки уведомлений и (если нужен список labels) надписи вроде «Нет прошлых уведомлений»
static void COCCollectCells(UIView *v, int depth, int *budget, UIView *skip,
                            NSMutableArray<UIView *> *out, NSMutableArray<UIView *> *labels) {
    if (depth > 14) return;
    for (UIView *s in v.subviews) {
        if (--(*budget) <= 0) return;
        if (s == skip || s.hidden) continue;
        if (COCIsNotifCell(s)) { [out addObject:s]; continue; }
        if (labels) {
            if ([s isKindOfClass:[UILabel class]]) {
                NSString *t = ((UILabel *)s).text;
                if ([t stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]].length > 0) {
                    [labels addObject:s];
                }
                continue;
            }
            if ([s isKindOfClass:[UIControl class]]) continue;     // кнопки («Очистить») не считаем
            const char *n = object_getClassName(s);
            if (n && (strstr(n, "NoOlder") || strstr(n, "Empty") || strstr(n, "RevealHint") ||
                      strstr(n, "LegibilityLabel") || strstr(n, "HistoryHint"))) {
                [labels addObject:s];
                continue;
            }
        }
        COCCollectCells(s, depth + 1, budget, skip, out, labels);
    }
}

#pragma mark - Таймер анимации (через слабую ссылку, чтобы не удерживать вид)

@interface COCClockView (Driver)
- (void)displayTick:(CADisplayLink *)link;
@end

@interface COCLinkProxy : NSObject
- (instancetype)initWithTarget:(COCClockView *)t;
- (void)fire:(CADisplayLink *)l;
@end

@implementation COCLinkProxy {
    __weak COCClockView *_t;
}
- (instancetype)initWithTarget:(COCClockView *)t {
    if ((self = [super init])) _t = t;
    return self;
}
- (void)fire:(CADisplayLink *)l {
    COCClockView *t = _t;
    if (t) [t displayTick:l]; else [l invalidate];
}
@end


@interface COCClockView (Gesture) <UIGestureRecognizerDelegate>
@end

#pragma mark - Редактор размера и положения (двойной тап по часам на экране блокировки)

@interface COCClockView (Editor)
- (CGRect)editorFrame;              // рамка цифр в развёрнутом виде
- (CGRect)editorDragFrame;          // цифры + дата: за что можно тянуть
- (void)editorSnapshot;             // запомнить значения перед жестом
- (void)editorMoveBy:(CGPoint)d;
- (void)editorResizeCorner:(CGPoint)corner lockRatio:(BOOL)lock;
- (void)editorReset;
- (void)endEditingSave:(BOOL)save;
// Виджеты
- (NSInteger)editorCardCount;
- (CGRect)editorCardFrameAtIndex:(NSInteger)i;
- (void)editorSnapshotWidgets;
- (void)editorMoveWidgetsBy:(CGPoint)d;
- (void)editorRemoveCardAtIndex:(NSInteger)i;
- (NSArray<NSNumber *> *)editorMissingTypes;
- (void)editorAddType:(NSInteger)t;
- (BOOL)editorHasRoom;
- (BOOL)editorSlotMode;
- (NSArray<NSValue *> *)editorSlotFrames;
- (void)editorBeginDragCardAtIndex:(NSInteger)i;
- (void)editorDragTranslation:(CGPoint)tr;
- (void)editorEndDrag;
- (BOOL)editorCanResize;
- (BOOL)editorIsLongAtIndex:(NSInteger)i;
- (BOOL)editorSetLong:(BOOL)lg atIndex:(NSInteger)i;
// Ширина цифр и вариант часов прямо из редактора
- (CGFloat)editorDigitWidth;                 // в процентах, 100 = как раньше
- (void)editorSetDigitWidth:(CGFloat)pct;
- (NSInteger)editorStyle;
- (void)editorSetStyle:(NSInteger)st;
@end

static NSString *COCWidgetName(NSInteger t) {
    switch (t) {
        case 0: return @"Будильник";
        case 1: return @"Погода";
        case 2: return @"Батарея";
        case 3: return @"Дата";
        case 4: return @"Заметка";
        case 5: return @"Память";
        case 6: return @"Восход/закат";
        case 7: return @"Луна";
        case 8: return @"Мировое время";
        case 9: return @"Отсчёт";
        case 10: return @"Год";
    }
    return @"Виджет";
}

@interface COCEditorView : UIView <UIGestureRecognizerDelegate>
- (instancetype)initWithClock:(COCClockView *)clock;
- (void)refresh;
@end

@implementation COCEditorView {
    __weak COCClockView *_clock;
    UIView *_frameV;
    UIView *_gripV;
    UIButton *_done, *_cancel, *_reset, *_ratio, *_add;
    UILabel *_title, *_hint;
    UISegmentedControl *_styleSeg;
    UISlider *_widthSlider;
    UILabel *_widthLbl, *_widthVal;
    UIView *_panel;
    BOOL _panelOpen;
    CGFloat _panelH;
    NSMutableArray<UIView *> *_outlines;
    NSMutableArray<UIButton *> *_badges;
    NSMutableArray<UIView *> *_grips;      // ручки размера на виджетах (малый ↔ длинный)
    NSMutableArray<UIView *> *_slotViews;  // пунктирные рамки ячеек, куда можно поставить виджет
    NSInteger _resizeIdx;
    NSInteger _dragCard;                   // какой виджет перетаскивают (режим 3 в варианте с ячейками)
    BOOL _dragSlots;
    BOOL _resizeStartLong;
    UIPanGestureRecognizer *_pan;
    int _mode;                  // 0 — нет, 1 — перенос часов, 2 — размер часов, 3 — перенос виджетов, 4 — размер виджета
    CGPoint _startCorner;
    BOOL _keepRatio;
}

static UIButton *COCPill(NSString *title, UIColor *bg, UIColor *fg) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:fg forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    b.backgroundColor = bg;
    b.contentEdgeInsets = UIEdgeInsetsMake(8, 13, 8, 13);
    b.layer.cornerRadius = 18;
    [b sizeToFit];
    CGRect f = b.frame;
    f.size.height = 36;
    b.frame = f;
    return b;
}

- (instancetype)initWithClock:(COCClockView *)clock {
    if ((self = [super initWithFrame:CGRectZero])) {
        _clock = clock;
        _keepRatio = YES;
        _outlines = [NSMutableArray array];
        _badges = [NSMutableArray array];
        _grips = [NSMutableArray array];
        _slotViews = [NSMutableArray array];
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.30];
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        _frameV = [[UIView alloc] init];
        _frameV.userInteractionEnabled = NO;
        _frameV.backgroundColor = [UIColor colorWithWhite:1 alpha:0.06];
        _frameV.layer.cornerRadius = 26;
        _frameV.layer.borderWidth = 1.5;
        _frameV.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.85].CGColor;
        if (@available(iOS 13.0, *)) _frameV.layer.cornerCurve = kCACornerCurveContinuous;
        [self addSubview:_frameV];

        // Уголок для изменения размера часов — дуга в правом нижнем углу рамки
        _gripV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 40, 40)];
        _gripV.userInteractionEnabled = NO;
        CAShapeLayer *arc = [CAShapeLayer layer];
        UIBezierPath *bp = [UIBezierPath bezierPathWithArcCenter:CGPointMake(8, 8) radius:22
                                                      startAngle:0 endAngle:M_PI_2 clockwise:YES];
        arc.path = bp.CGPath;
        arc.fillColor = NULL;
        arc.strokeColor = [UIColor whiteColor].CGColor;
        arc.lineWidth = 5;
        arc.lineCap = kCALineCapRound;
        [_gripV.layer addSublayer:arc];
        [self addSubview:_gripV];

        UIColor *dark = [UIColor colorWithWhite:0.12 alpha:0.62];
        UIColor *gold = [UIColor colorWithRed:0.86 green:0.69 blue:0.26 alpha:1];
        _cancel = COCPill(@"Отмена", dark, [UIColor whiteColor]);
        _done = COCPill(@"Готово", gold, [UIColor blackColor]);
        _reset = COCPill(@"Сбросить", dark, [UIColor whiteColor]);
        _add = COCPill(@"+ Виджет", dark, [UIColor whiteColor]);
        _ratio = COCPill(@"Пропорции: вкл", dark, [UIColor whiteColor]);
        [_cancel addTarget:self action:@selector(onCancel) forControlEvents:UIControlEventTouchUpInside];
        [_done addTarget:self action:@selector(onDone) forControlEvents:UIControlEventTouchUpInside];
        [_reset addTarget:self action:@selector(onReset) forControlEvents:UIControlEventTouchUpInside];
        [_add addTarget:self action:@selector(onAdd) forControlEvents:UIControlEventTouchUpInside];
        [_ratio addTarget:self action:@selector(onRatio) forControlEvents:UIControlEventTouchUpInside];
        for (UIButton *b in @[ _cancel, _done, _reset, _add, _ratio ]) [self addSubview:b];

        // Вариант часов (1 — вертикальные, 2 — компактные, 3 — большие) и ширина цифр — внизу, под часами
        _styleSeg = [[UISegmentedControl alloc] initWithItems:@[ @"Вертикальные", @"Компактные", @"Большие" ]];
        _styleSeg.selectedSegmentIndex = MAX(0, MIN(2, [clock editorStyle] - 1));
        _styleSeg.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.62];
        if (@available(iOS 13.0, *)) _styleSeg.selectedSegmentTintColor = gold;
        [_styleSeg setTitleTextAttributes:@{ NSForegroundColorAttributeName: [UIColor whiteColor],
                                             NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold] }
                                 forState:UIControlStateNormal];
        [_styleSeg setTitleTextAttributes:@{ NSForegroundColorAttributeName: [UIColor blackColor],
                                             NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold] }
                                 forState:UIControlStateSelected];
        [_styleSeg addTarget:self action:@selector(onStyle:) forControlEvents:UIControlEventValueChanged];
        [self addSubview:_styleSeg];

        _widthLbl = [[UILabel alloc] init];
        _widthLbl.text = @"Ширина цифр";
        _widthLbl.textColor = [UIColor whiteColor];
        _widthLbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
        [self addSubview:_widthLbl];
        _widthVal = [[UILabel alloc] init];
        _widthVal.textColor = [UIColor colorWithWhite:1 alpha:0.85];
        _widthVal.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightMedium];
        _widthVal.textAlignment = NSTextAlignmentRight;
        [self addSubview:_widthVal];
        _widthSlider = [[UISlider alloc] init];
        _widthSlider.minimumValue = 70;
        _widthSlider.maximumValue = 130;
        _widthSlider.value = [clock editorDigitWidth];
        _widthSlider.minimumTrackTintColor = gold;
        _widthSlider.maximumTrackTintColor = [UIColor colorWithWhite:1 alpha:0.35];
        [_widthSlider addTarget:self action:@selector(onWidth:) forControlEvents:UIControlEventValueChanged];
        [self addSubview:_widthSlider];
        _widthVal.text = [NSString stringWithFormat:@"%d%%", (int)round(_widthSlider.value)];

        _panel = [[UIView alloc] init];
        _panel.hidden = YES;
        [self addSubview:_panel];

        _title = [[UILabel alloc] init];
        _title.text = @"Экран блокировки · v0.15";
        _title.textColor = [UIColor whiteColor];
        _title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
        [_title sizeToFit];
        [self addSubview:_title];

        _hint = [[UILabel alloc] init];
        _hint.text = @"Тяни часы и виджеты · уголок — размер часов · ↔ — малый/длинный виджет";
        _hint.textColor = [UIColor colorWithWhite:1 alpha:0.85];
        _hint.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        _hint.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_hint];

        _pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
        _pan.delegate = self;
        _pan.maximumNumberOfTouches = 1;
        [self addGestureRecognizer:_pan];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    CGFloat top = MAX(self.safeAreaInsets.top, 20) + 6;
    _cancel.frame = CGRectMake(16, top, _cancel.bounds.size.width, 36);
    _done.frame = CGRectMake(W - 16 - _done.bounds.size.width, top, _done.bounds.size.width, 36);
    _title.center = CGPointMake(W / 2, top + 18);

    // Нижняя зона (три ряда, заканчивается выше кнопок экрана блокировки): вариант часов, ширина цифр, кнопки
    CGFloat gap = 8;
    CGFloat rowBtn = H - 125 - 36;
    CGFloat rowSl = rowBtn - 8 - 30;
    CGFloat rowSeg = rowSl - 8 - 32;
    CGFloat by = rowSeg;
    CGFloat total = _reset.bounds.size.width + _add.bounds.size.width + _ratio.bounds.size.width + 2 * gap;
    CGFloat x0 = (W - total) / 2;
    _reset.frame = CGRectMake(x0, rowBtn, _reset.bounds.size.width, 36);
    _add.frame = CGRectMake(CGRectGetMaxX(_reset.frame) + gap, rowBtn, _add.bounds.size.width, 36);
    _ratio.frame = CGRectMake(CGRectGetMaxX(_add.frame) + gap, rowBtn, _ratio.bounds.size.width, 36);
    _styleSeg.frame = CGRectMake(16, rowSeg, W - 32, 32);
    _widthLbl.frame = CGRectMake(20, rowSl, 104, 30);
    _widthVal.frame = CGRectMake(W - 20 - 46, rowSl, 46, 30);
    _widthSlider.frame = CGRectMake(CGRectGetMaxX(_widthLbl.frame) + 4, rowSl,
                                    CGRectGetMinX(_widthVal.frame) - 8 - (CGRectGetMaxX(_widthLbl.frame) + 4), 30);
    _hint.frame = CGRectMake(16, by - 26, W - 32, 20);
    [self layoutPanelWidth:W - 32 bottom:by - 32 left:16];
    [self refresh];
}

// Панель выбора нового виджета: кнопки типов, которых ещё нет на экране
- (void)layoutPanelWidth:(CGFloat)w bottom:(CGFloat)bottom left:(CGFloat)left {
    for (UIView *v in [_panel.subviews copy]) [v removeFromSuperview];
    NSArray<NSNumber *> *missing = [_clock editorMissingTypes];
    BOOL room = [_clock editorHasRoom];
    _add.alpha = (missing.count && room) ? 1 : 0.4;
    if (!_panelOpen || missing.count == 0 || !room) { _panel.hidden = YES; return; }
    UIColor *light = [UIColor colorWithWhite:1 alpha:0.9];
    CGFloat x = 0, y = 0, rowH = 42;
    for (NSNumber *t in missing) {
        UIButton *b = COCPill(COCWidgetName(t.integerValue), light, [UIColor blackColor]);
        b.tag = t.integerValue;
        [b addTarget:self action:@selector(onPickType:) forControlEvents:UIControlEventTouchUpInside];
        if (x + b.bounds.size.width > w && x > 0) { x = 0; y += rowH; }
        b.frame = CGRectMake(x, y, b.bounds.size.width, 36);
        x += b.bounds.size.width + 8;
        [_panel addSubview:b];
    }
    _panelH = y + 36;
    _panel.frame = CGRectMake(left, bottom - _panelH, w, _panelH);
    _panel.hidden = NO;
}

// Рамки: вокруг часов, вокруг каждого виджета (с кнопкой «−»), уголок размера
- (void)refresh {
    COCClockView *c = _clock;
    if (!c) return;
    [c layoutIfNeeded];
    CGRect f = CGRectInset([c editorFrame], -12, -12);
    _frameV.frame = f;
    _gripV.frame = CGRectMake(CGRectGetMaxX(f) - 36, CGRectGetMaxY(f) - 36, 40, 40);

    NSArray<NSValue *> *slots = [c editorSlotFrames];
    while (_slotViews.count < slots.count) {
        UIView *v = [[UIView alloc] init];
        v.userInteractionEnabled = NO;
        v.layer.borderWidth = 1;
        v.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.30].CGColor;
        v.layer.cornerRadius = 18;
        [self insertSubview:v aboveSubview:_frameV];
        [_slotViews addObject:v];
    }
    while (_slotViews.count > slots.count) { [_slotViews.lastObject removeFromSuperview]; [_slotViews removeLastObject]; }
    for (NSUInteger k = 0; k < slots.count; k++) _slotViews[k].frame = slots[k].CGRectValue;

    NSInteger n = [c editorCardCount];
    while ((NSInteger)_outlines.count < n) {
        UIView *o = [[UIView alloc] init];
        o.userInteractionEnabled = NO;
        o.layer.borderWidth = 1.2;
        o.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.8].CGColor;
        [self insertSubview:o aboveSubview:_frameV];
        [_outlines addObject:o];

        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(0, 0, 36, 36);                       // большая зона нажатия
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(6, 6, 24, 24)];
        dot.userInteractionEnabled = NO;
        dot.backgroundColor = [UIColor colorWithRed:0.93 green:0.27 blue:0.25 alpha:1];
        dot.layer.cornerRadius = 12;
        UILabel *minus = [[UILabel alloc] initWithFrame:dot.bounds];
        minus.text = @"−";
        minus.textColor = [UIColor whiteColor];
        minus.textAlignment = NSTextAlignmentCenter;
        minus.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
        [dot addSubview:minus];
        [b addSubview:dot];
        [b addTarget:self action:@selector(onBadge:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:b];
        [_badges addObject:b];

        // Ручка размера виджета: маленький кружок ↔ в правом нижнем углу
        UIView *gr = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 26, 26)];
        gr.userInteractionEnabled = NO;
        gr.backgroundColor = [UIColor colorWithWhite:1 alpha:0.95];
        gr.layer.cornerRadius = 13;
        UILabel *ar = [[UILabel alloc] initWithFrame:gr.bounds];
        ar.text = @"↔";
        ar.textColor = [UIColor blackColor];
        ar.textAlignment = NSTextAlignmentCenter;
        ar.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
        [gr addSubview:ar];
        [self addSubview:gr];
        [_grips addObject:gr];
    }
    while ((NSInteger)_outlines.count > n) {
        [_outlines.lastObject removeFromSuperview];
        [_outlines removeLastObject];
        [_badges.lastObject removeFromSuperview];
        [_badges removeLastObject];
        [_grips.lastObject removeFromSuperview];
        [_grips removeLastObject];
    }
    for (NSInteger i = 0; i < n; i++) {
        CGRect cf = [c editorCardFrameAtIndex:i];
        UIView *o = _outlines[i];
        o.frame = cf;
        o.layer.cornerRadius = MIN(18, cf.size.width / 2);
        UIButton *b = _badges[i];
        b.tag = i;
        b.center = CGPointMake(cf.origin.x + 2, cf.origin.y + 2);
        [self bringSubviewToFront:b];
        UIView *gv = _grips[i];
        gv.hidden = ![c editorCanResize];
        gv.center = [self widgetGripCenter:cf];
        [self bringSubviewToFront:gv];
    }
}

- (CGPoint)widgetGripCenter:(CGRect)cf {
    return CGPointMake(CGRectGetMaxX(cf) - 15, CGRectGetMaxY(cf) - 15);
}

- (CGPoint)gripCenter {
    return CGPointMake(CGRectGetMaxX(_frameV.frame) - 14, CGRectGetMaxY(_frameV.frame) - 14);
}

- (void)onCancel { [_clock endEditingSave:NO]; }
- (void)onDone { [_clock endEditingSave:YES]; }
- (void)onReset {
    [_clock editorReset];
    _panelOpen = NO;
    _widthSlider.value = [_clock editorDigitWidth];
    _widthVal.text = [NSString stringWithFormat:@"%d%%", (int)round(_widthSlider.value)];
    [self setNeedsLayout];
}
- (void)onWidth:(UISlider *)sl {
    float v = roundf(sl.value);
    if (fabsf(v - 100) < 3) v = 100;                      // липнет к исходной ширине
    if (v != sl.value) sl.value = v;
    _widthVal.text = [NSString stringWithFormat:@"%d%%", (int)v];
    [_clock editorSetDigitWidth:v];
}
- (void)onStyle:(UISegmentedControl *)sc {
    _panelOpen = NO;
    [_clock editorSetStyle:sc.selectedSegmentIndex + 1];
    [self setNeedsLayout];
}
- (void)onAdd {
    if (![_clock editorMissingTypes].count || ![_clock editorHasRoom]) return;
    _panelOpen = !_panelOpen;
    [self setNeedsLayout];
}
- (void)onPickType:(UIButton *)b {
    [_clock editorAddType:b.tag];
    _panelOpen = NO;
    [self setNeedsLayout];
}
- (void)onBadge:(UIButton *)b {
    [_clock editorRemoveCardAtIndex:b.tag];
    [self setNeedsLayout];
}
- (void)onRatio {
    _keepRatio = !_keepRatio;
    [_ratio setTitle:_keepRatio ? @"Пропорции: вкл" : @"Пропорции: выкл" forState:UIControlStateNormal];
    [_ratio sizeToFit];
    CGRect r = _ratio.frame; r.size.height = 36; _ratio.frame = r;
    [self setNeedsLayout];
}

#pragma mark Жесты

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
    if (g != _pan) return [super gestureRecognizerShouldBegin:g];
    COCClockView *c = _clock;
    if (!c) return NO;
    CGPoint p = [_pan locationInView:self];
    CGPoint t = [_pan translationInView:self];
    CGPoint s = CGPointMake(p.x - t.x, p.y - t.y);          // где палец лёг
    CGPoint gc = [self gripCenter];
    if (hypot(s.x - gc.x, s.y - gc.y) < 44) { _mode = 2; return YES; }
    if ([c editorCanResize]) {
        for (NSInteger i = [c editorCardCount] - 1; i >= 0; i--) {
            CGPoint wg = [self widgetGripCenter:[c editorCardFrameAtIndex:i]];
            if (hypot(s.x - wg.x, s.y - wg.y) < 26) {
                _mode = 4;
                _resizeIdx = i;
                _resizeStartLong = [c editorIsLongAtIndex:i];
                return YES;
            }
        }
    }
    for (NSInteger i = [c editorCardCount] - 1; i >= 0; i--) {
        if (CGRectContainsPoint(CGRectInset([c editorCardFrameAtIndex:i], -6, -6), s)) {
            _mode = 3;
            _dragCard = i;
            _dragSlots = [c editorSlotMode];
            return YES;
        }
    }
    if (CGRectContainsPoint(CGRectInset([c editorDragFrame], -16, -16), s)) { _mode = 1; return YES; }
    _mode = 0;
    return NO;
}

// Пока тянем рамку, системные жесты (свайпы страниц) ждут — иначе экран уезжает из-под пальца
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)o {
    return g == _pan && o != _pan;
}

- (void)onPan:(UIPanGestureRecognizer *)g {
    COCClockView *c = _clock;
    if (!c) return;
    CGPoint t = [g translationInView:self];
    switch (g.state) {
        case UIGestureRecognizerStateBegan:
            if (_mode == 4) {
                // ничего не запоминаем: состояние берём из _resizeStartLong
            } else if (_mode == 3 && _dragSlots) {
                [c editorBeginDragCardAtIndex:_dragCard];
            } else if (_mode == 3) {
                [c editorSnapshotWidgets];
            } else {
                [c editorSnapshot];
                _startCorner = CGPointMake(CGRectGetMaxX([c editorFrame]), CGRectGetMaxY([c editorFrame]));
            }
            break;
        case UIGestureRecognizerStateChanged:
            if (_mode == 1) [c editorMoveBy:t];
            else if (_mode == 2) [c editorResizeCorner:CGPointMake(_startCorner.x + t.x, _startCorner.y + t.y)
                                            lockRatio:_keepRatio];
            else if (_mode == 3 && _dragSlots) [c editorDragTranslation:t];
            else if (_mode == 3) [c editorMoveWidgetsBy:t];
            else if (_mode == 4) {
                // Два положения: вправо — длинный, влево — малый (с небольшим запасом против дрожания)
                CGFloat thr = 36;
                BOOL wantLong = _resizeStartLong ? (t.x > -thr) : (t.x > thr);
                [c editorSetLong:wantLong atIndex:_resizeIdx];
            }
            [self refresh];
            break;
        default:
            if (_mode == 3 && _dragSlots) [c editorEndDrag];
            _mode = 0;
            [self refresh];
            break;
    }
}

// Касания вне наших элементов тоже ловим — под редактором ничего не должно нажиматься
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *v = [super hitTest:point withEvent:event];
    return v ?: self;
}

@end

@implementation COCClockView {
    COCDigitsView *_hoursV;
    COCDigitsView *_minsV;
    UILabel *_dateL;        // дата в развёрнутом виде (1–2: три строки, 3: одна строка)
    UILabel *_weatherL;     // только в варианте 3 (справа в строке даты)
    UILabel *_dateS;        // малая дата справа (для свёрнутых часов)
    UILabel *_dbg;          // отладочная строка
    NSMutableArray<COCWidgetCard *> *_cards;
    NSMutableArray<NSNumber *> *_wList;                     // типы виджетов по порядку
    CGPoint _wOff;                                          // общий сдвиг всех виджетов от места по умолчанию
    NSTimer *_timer;
    NSDateFormatter *_fmt;
    UIColor *_tint;
    BOOL _duo, _outline;
    CGFloat _boost;

    // Кэш настроек
    BOOL _enabled, _use24, _wEnPref, _showWeather;
    NSInteger _style, _colorIdx;
    CGFloat _pT, _pL, _pB, _pR;
    CGFloat _size, _w, _h, _op, _ox, _oy;
    CGFloat _wOp, _wRad, _wScale, _wTone, _bold, _digitW, _sessDigitW;
    NSInteger _sessStyle;
    NSMutableDictionary<NSNumber *, NSDictionary *> *_profCache;   // профили вариантов, правленные в этой сессии
    NSString *_txt, *_city, *_worldZone, *_cdTitle, *_cdDate;
    NSMutableSet<NSNumber *> *_wLong;        // типы виджетов в длинном виде
    NSSet<NSNumber *> *_sessLong;
    BOOL _animLayout;
    BOOL _depth;                             // экспериментальный эффект глубины включён
    id _depthMask;                           // CGImage маски (альфа = 1 − передний план)
    NSString *_depthSig;                     // отпечаток обоев, для которых посчитана маска
    NSDate *_depthChecked;
    BOOL _depthBusy;
    CALayer *_maskH, *_maskM;                // маски на цифры часов и минут
    BOOL _land, _landHide;                   // горизонтальная ориентация / настройка «скрывать часы в ней»
    NSInteger _wShown;                       // сколько виджетов из списка помещается в текущем варианте
    NSMutableDictionary<NSNumber *, NSNumber *> *_wSlots;   // тип виджета -> номер ячейки (варианты 1 и 3)
    NSDictionary<NSNumber *, NSNumber *> *_sessSlots;
    NSInteger _dragIdx;                      // какой виджет сейчас несут пальцем (-1 — никакой)
    CGPoint _dragStart, _dragOrigin;
    BOOL _cEnabled, _cForce, _debug;
    CGFloat _cSpeed, _cDist;

    // Раскладки «развёрнуто» / «свёрнуто» и состояние анимации
    COCLayoutOut _E, _C;
    BOOL _hasLayout;
    CADisplayLink *_link;
    CFTimeInterval _lastTS, _activeUntil;
    CGFloat _prog, _vel, _target;
    BOOL _inter;
    NSInteger _cellCount;
    CGFloat _topSeen;
    NSString *_src;
    NSMutableArray<UIView *> *_cells;      // кэш ячеек при сканировании всего окна
    CFTimeInterval _lastScan;

    // Редактор размера и положения
    BOOL _editing;
    COCEditorView *_editor;
    UITapGestureRecognizer *_lp;          // двойной тап по часам — открыть редактор
    CGFloat _sess[5];        // size, width, height, offsetX, offsetY на момент входа в редактор
    CGFloat _snap[5];        // то же перед текущим жестом
    CGRect _snapFrame;
    NSArray<NSNumber *> *_sessList;
    CGPoint _sessOff;
    BOOL _sizeSnapLong;
    CGPoint _cardSnap;
    NSTimer *_keepTimer;
    CFTimeInterval _editStart;
    NSInteger _labelCount;
    CGFloat _scrollBase, _scrollD;
    BOOL _scrollHaveBase, _histFlag;
    NSString *_lblNames;
}

+ (void)registerListView:(UIView *)view {
    COCListHint = view;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor clearColor];
        _cards = [NSMutableArray array];
        _dragIdx = -1;
        _cells = [NSMutableArray array];
        _fmt = [[NSDateFormatter alloc] init];
        _fmt.locale = [NSLocale currentLocale];

        UIDevice.currentDevice.batteryMonitoringEnabled = YES;

        _hoursV = [[COCDigitsView alloc] init];
        [self addSubview:_hoursV];
        _minsV = [[COCDigitsView alloc] init];
        [self addSubview:_minsV];

        _dateL = [[UILabel alloc] init];
        _dateL.textAlignment = NSTextAlignmentLeft;
        [self addSubview:_dateL];

        _weatherL = [[UILabel alloc] init];
        _weatherL.textAlignment = NSTextAlignmentRight;
        [self addSubview:_weatherL];

        _dateS = [[UILabel alloc] init];
        _dateS.textAlignment = NSTextAlignmentRight;
        _dateS.numberOfLines = 0;
        [self addSubview:_dateS];

        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(weatherUpdated)
                                                     name:COCWeatherUpdated object:nil];
        [self reloadPrefs];
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [_timer invalidate];
    [_link invalidate];
    [_keepTimer invalidate];
    [self setKeepAwake:NO];
    [_lp.view removeGestureRecognizer:_lp];
}

// Часы не перехватывают касания: свайпы, камера, фонарик работают как обычно.
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    return nil;
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window && _editing) [self endEditingSave:NO];
    if (self.window) [self attachLongPress];
    else if (_lp) { [_lp.view removeGestureRecognizer:_lp]; _lp = nil; }
    [_timer invalidate];
    _timer = nil;
    if (self.window) {
        if (_colorIdx == 8) {            // обои могли смениться
            [self updateColors];
            [self refreshContent];
        }
        _timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick)
                                                userInfo:nil repeats:YES];
        [self refreshContent];
    }
    [self syncLink];
}

- (void)updateColors {
    UIColor *h = nil, *m = nil;
    COCClockColors(_colorIdx, _duo, &h, &m);
    if (_duo) {
        // Часы ярче и плотнее минут: часы светлеют, минуты становятся чуть прозрачнее
        CGFloat b = MAX(0, MIN(100, _boost)) / 100.0;
        h = COCMixWhite(h, 0.35 * b);
        CGFloat r = 1, g = 1, bl = 1, a = 1;
        [m getRed:&r green:&g blue:&bl alpha:&a];
        m = [UIColor colorWithRed:r green:g blue:bl alpha:1.0 - 0.55 * b];
    }
    _hoursV.color = h;
    _minsV.color = m;
    _hoursV.outlineAlpha = _outline ? 0.38 : 0;
    _minsV.outlineAlpha = _outline ? 0.38 : 0;
    _hoursV.bold = _bold;
    _minsV.bold = _bold;
    _hoursV.widthScale = _digitW;
    _minsV.widthScale = _digitW;
    _tint = h;
}

- (void)tick { [self refreshContent]; }
- (void)weatherUpdated { [self refreshContent]; [self setNeedsLayout]; }

#pragma mark Эффект глубины (экспериментально)

// Раз в ~15 секунд (и при смене настройки) смотрим, не сменились ли обои; маску считаем в фоне
- (void)updateDepth {
    if (!_depth || !_enabled || _land) { [self applyDepthMasks]; return; }
    if (_depthBusy) return;
    if (_depthChecked && -[_depthChecked timeIntervalSinceNow] < 15) { [self applyDepthMasks]; return; }
    _depthChecked = [NSDate date];
    UIImage *img = COCDepthWallpaper();
    if (!img) { _depthMask = nil; _depthSig = nil; [self applyDepthMasks]; return; }
    _depthBusy = YES;
    NSString *known = _depthSig;
    BOOL have = (_depthMask != nil);
    __weak COCClockView *ws = self;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        NSString *sig = COCImageSig(img);
        CGImageRef m = NULL;
        if (!(have && [sig isEqualToString:known])) m = COCDepthMaskFor(img);
        dispatch_async(dispatch_get_main_queue(), ^{
            COCClockView *s = ws;
            if (!s) { if (m) CGImageRelease(m); return; }
            s->_depthBusy = NO;
            if (m) { s->_depthMask = CFBridgingRelease(m); s->_depthSig = sig; }
            else if (!(have && [sig isEqualToString:known])) { s->_depthMask = nil; s->_depthSig = nil; }
            [s applyDepthMasks];
        });
    });
}

- (void)applyDepthMasks {
    BOOL on = _depth && _enabled && !_land && !_editing && _depthMask != nil;
    if (!on) {
        if (_hoursV.layer.mask) _hoursV.layer.mask = nil;
        if (_minsV.layer.mask) _minsV.layer.mask = nil;
        return;
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (!_maskH) { _maskH = [CALayer layer]; _maskM = [CALayer layer]; }
    for (CALayer *m in @[ _maskH, _maskM ]) {
        if (m.contents != _depthMask) m.contents = _depthMask;
        m.contentsGravity = kCAGravityResizeAspectFill;   // обои на экране блокировки показаны «по заполнению»
        m.magnificationFilter = kCAFilterLinear;
        m.masksToBounds = YES;
    }
    if (_hoursV.layer.mask != _maskH) _hoursV.layer.mask = _maskH;
    if (_minsV.layer.mask != _maskM) _minsV.layer.mask = _maskM;
    [CATransaction commit];
    [self layoutDepthMasks];
}

// Маска лежит на всём экране, поэтому её рамка — в координатах самих цифр
- (void)layoutDepthMasks {
    if (!_hoursV.layer.mask) return;
    CGSize S = self.bounds.size;
    _maskH.frame = CGRectMake(-_hoursV.frame.origin.x, -_hoursV.frame.origin.y, S.width, S.height);
    _maskM.frame = CGRectMake(-_minsV.frame.origin.x, -_minsV.frame.origin.y, S.width, S.height);
}

#pragma mark Настройки

- (void)reloadPrefs {
    _enabled  = COCB(@"enabled", YES);
    if (!_editing) _style = (NSInteger)COCF(@"layout", 1);
    _use24    = COCB(@"use24h", YES);
    _colorIdx = (NSInteger)COCF(@"clockColor", 0);
    _duo      = COCB(@"duoTone", YES);
    _boost    = COCF(@"hourBoost", 50);
    _outline  = COCB(@"digitOutline", YES);
    _bold     = COCF(@"digitBold", 45) / 100.0;

    _pT = COCF(@"padTop", 110);
    _pL = COCF(@"padLeft", 24);
    _pB = COCF(@"padBottom", 0);
    _pR = COCF(@"padRight", 24);

    // Размер, положение, ширина цифр и виджеты — профиль своего варианта часов (loadWidgetList); во время правки не трогаем
    _op   = COCF(@"clockOpacity", 100);

    _wEnPref  = COCB(@"widgetsEnabled", YES);
    if (!_editing) [self loadWidgetList];
    _txt      = COCS(@"widgetTextValue", @"ColorOS");
    _worldZone = COCS(@"worldZone", @"Asia/Tokyo");
    _cdTitle   = COCS(@"countdownTitle", @"Новый год");
    _cdDate    = COCS(@"countdownDate", @"2027-01-01");
    _wOp      = COCF(@"widgetFill", 60);
    _wTone    = COCF(@"widgetTone", -80);
    _wRad     = COCF(@"widgetRadius", 18);
    _wScale   = COCF(@"widgetScale", 100);
    _showWeather = COCB(@"showWeather", YES);
    _city        = COCS(@"weatherCity", @"Moscow");

    // Малые часы при уведомлениях
    _cEnabled = COCB(@"collapseEnabled", YES);
    _cSpeed   = MAX(30, MIN(300, COCF(@"collapseSpeed", 100)));
    _cDist    = MAX(40, MIN(600, COCF(@"collapseDistance", 140)));
    _cForce   = COCB(@"collapseForce", NO);
    _debug    = COCB(@"debugOverlay", NO);
    _landHide = COCB(@"landscapeHide", NO);
    BOOL depthWas = _depth;
    _depth    = COCB(@"depthEffect", NO);
    if (_depth != depthWas) _depthChecked = nil;

    if (_style < 1 || _style > 3) _style = 1;

    self.hidden = !_enabled;

    [self updateColors];

    [self rebuildCards];

    [self refreshContent];
    [self setNeedsLayout];
    [self syncLink];
    [self updateDepth];
}

#pragma mark Виджеты (список и положение хранятся в настройках)

static id COCCopyPref(NSString *key) {
    CFPropertyListRef v = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)COC_DOMAIN);
    return CFBridgingRelease(v);
}

// Профиль варианта часов: свои размер, положение, ширина цифр и виджеты. Лежит в настройке «profiles»
// {"1": {...}, "2": {...}, "3": {...}}. Если профиля ещё нет — берутся прежние общие значения.
static NSDictionary *COCProfileDict(NSInteger st) {
    id all = COCCopyPref(@"profiles");
    if (![all isKindOfClass:[NSDictionary class]]) return nil;
    id p = all[[NSString stringWithFormat:@"%ld", (long)st]];
    return [p isKindOfClass:[NSDictionary class]] ? p : nil;
}

static double COCProfNum(NSDictionary *p, NSString *key, NSString *legacy, double def) {
    id v = p[key];
    if ([v isKindOfClass:[NSNumber class]]) return [v doubleValue];
    return COCF(legacy, def);
}

static id COCProfObj(NSDictionary *p, NSString *key, NSString *legacy) {
    id v = p[key];
    return v ?: (legacy ? COCCopyPref(legacy) : nil);
}

- (void)loadWidgetList { [self applyProfile:COCProfileDict(_style)]; }

// Текущее состояние редактируемых настроек как профиль
- (NSDictionary *)snapshotProfile {
    NSMutableDictionary *sd = [NSMutableDictionary dictionary];
    for (NSNumber *k in _wSlots) sd[[k stringValue]] = _wSlots[k];
    return @{ @"size": @(_size), @"width": @(_w), @"height": @(_h), @"offsetX": @(_ox), @"offsetY": @(_oy),
              @"digitWidth": @(round(_digitW * 100.0)),
              @"widgetList": [_wList copy] ?: @[],
              @"widgetLong": [_wLong allObjects] ?: @[],
              @"widgetSlots": sd,
              @"widgetPos": @[ @(_wOff.x), @(_wOff.y) ] };
}

- (void)applyProfile:(NSDictionary *)prof {
    _size = COCProfNum(prof, @"size", @"size", 100);
    _w    = COCProfNum(prof, @"width", @"width", 100);
    _h    = COCProfNum(prof, @"height", @"height", 100);
    _ox   = COCProfNum(prof, @"offsetX", @"offsetX", 0);
    _oy   = COCProfNum(prof, @"offsetY", @"offsetY", 0);
    _digitW = MAX(0.6, MIN(1.4, COCProfNum(prof, @"digitWidth", @"digitWidth", 100) / 100.0));

    NSArray *list = COCProfObj(prof, @"widgetList", @"widgetList");
    NSMutableArray<NSNumber *> *out = [NSMutableArray array];
    if ([list isKindOfClass:[NSArray class]]) {
        for (id o in list) {
            if (![o isKindOfClass:[NSNumber class]]) continue;
            NSInteger t = [o integerValue];
            if (t < 0 || t >= COC_TYPES) continue;
            if (![out containsObject:@(t)]) [out addObject:@(t)];
        }
    } else {
        // Список ещё не задавался — берём прежние переключатели (будильник и погода включены по умолчанию)
        BOOL on[5] = { COCB(@"widgetAlarm", YES), COCB(@"widgetWeather", YES), COCB(@"widgetBattery", NO),
                       COCB(@"widgetDate", NO), COCB(@"widgetText", NO) };
        for (NSInteger i = 0; i < 5; i++) if (on[i]) [out addObject:@(i)];
    }
    _wList = out;

    NSDictionary *sd = COCProfObj(prof, @"widgetSlots", _style == 3 ? @"widgetSlots3" : @"widgetSlots1");
    _wSlots = [NSMutableDictionary dictionary];
    if ([sd isKindOfClass:[NSDictionary class]]) {
        for (id k in sd) {
            id v = sd[k];
            if ([k isKindOfClass:[NSString class]] && [v isKindOfClass:[NSNumber class]])
                _wSlots[@([k integerValue])] = @([v integerValue]);
        }
    }

    NSArray *lg = COCProfObj(prof, @"widgetLong", @"widgetLong");
    _wLong = [NSMutableSet set];
    if ([lg isKindOfClass:[NSArray class]]) {
        for (id o in lg) if ([o isKindOfClass:[NSNumber class]]) [_wLong addObject:@([o integerValue])];
    }

    NSArray *pos = COCProfObj(prof, @"widgetPos", @"widgetPos");
    _wOff = CGPointZero;
    if ([pos isKindOfClass:[NSArray class]] && pos.count == 2) {
        _wOff = CGPointMake([pos[0] doubleValue], [pos[1] doubleValue]);
    }
    _hoursV.widthScale = _digitW;
    _minsV.widthScale = _digitW;
}

// ---- Ячейки виджетов ------------------------------------------------------------------

static BOOL COCSlotOK(const int *occ, int cell, int span, int cols, int rows) {
    if (cell < 0 || cell >= cols * rows) return NO;
    if (cell % cols + span > cols) return NO;
    for (int k = 0; k < span; k++) if (occ[cell + k] != -1) return NO;
    return YES;
}

static int COCSlotFirstFree(const int *occ, int span, int cols, int rows) {
    for (int c = 0; c < cols * rows; c++) if (COCSlotOK(occ, c, span, cols, rows)) return c;
    return -1;
}

- (int)spanOfType:(NSNumber *)t {
    int sp = COCSpanOf((int)_style, [_wLong containsObject:t] ? 1 : 0);
    return MIN(sp, COCSlotCols((int)_style));
}

// Раздаёт виджетам ячейки: сохранённые места сохраняются, новые встают в первую свободную.
// Кто не поместился — не показывается (остаётся в списке). Возвращает видимые типы в порядке списка.
- (NSArray<NSNumber *> *)assignSlots {
    NSMutableArray<NSNumber *> *vis = [NSMutableArray array];
    if (_style == 2) {
        _wSlots = [NSMutableDictionary dictionary];
        for (NSNumber *t in _wList) { if (vis.count >= 5) break; [vis addObject:t]; }
        return vis;
    }
    int cols = COCSlotCols((int)_style), rows = COCSlotRows((int)_style);
    int occ[COC_CELLS];
    for (int i = 0; i < COC_CELLS; i++) occ[i] = -1;
    NSMutableDictionary<NSNumber *, NSNumber *> *ns = [NSMutableDictionary dictionary];
    for (NSNumber *t in _wList) {
        NSNumber *sl = _wSlots[t];
        int sp = [self spanOfType:t];
        if (!sl || !COCSlotOK(occ, sl.intValue, sp, cols, rows)) continue;
        for (int k = 0; k < sp; k++) occ[sl.intValue + k] = t.intValue;
        ns[t] = sl;
    }
    for (NSNumber *t in _wList) {
        if (ns[t]) continue;
        int sp = [self spanOfType:t];
        int c = COCSlotFirstFree(occ, sp, cols, rows);
        if (c < 0) continue;
        for (int k = 0; k < sp; k++) occ[c + k] = t.intValue;
        ns[t] = @(c);
    }
    _wSlots = ns;
    for (NSNumber *t in _wList) if (ns[t]) [vis addObject:t];
    return vis;
}

- (void)fillOcc:(int *)occ except:(NSNumber *)ex {
    for (int i = 0; i < COC_CELLS; i++) occ[i] = -1;
    for (NSNumber *k in _wSlots) {
        if ([k isEqual:ex]) continue;
        int sp = [self spanOfType:k], c = _wSlots[k].intValue;
        for (int j = 0; j < sp && c + j < COC_CELLS; j++) occ[c + j] = k.intValue;
    }
}

// Ставит виджет в ячейку; занятое вытесняется (на старое место виджета или в первое свободное).
// NO — если вытесненным некуда деться, тогда ничего не меняется.
- (BOOL)slotPlaceType:(NSNumber *)t atCell:(int)cell {
    if (_style == 2) return NO;
    int cols = COCSlotCols((int)_style), rows = COCSlotRows((int)_style);
    int span = [self spanOfType:t];
    int col = cell % cols;
    if (col + span > cols) col = cols - span;
    if (col < 0) col = 0;
    int row = MAX(0, MIN(rows - 1, cell / cols));
    int nc = row * cols + col;
    int old = _wSlots[t] ? _wSlots[t].intValue : -1;

    int occ[COC_CELLS];
    [self fillOcc:occ except:t];
    NSMutableArray<NSNumber *> *disp = [NSMutableArray array];
    for (int j = 0; j < span; j++) {
        int o = occ[nc + j];
        if (o >= 0 && ![disp containsObject:@(o)]) [disp addObject:@(o)];
    }
    NSMutableDictionary *ns = [_wSlots mutableCopy];
    if (disp.count) {
        for (int c = 0; c < COC_CELLS; c++) if (occ[c] >= 0 && [disp containsObject:@(occ[c])]) occ[c] = -1;
        for (int j = 0; j < span; j++) occ[nc + j] = t.intValue;
        for (NSNumber *d in disp) {
            int sp = [self spanOfType:d];
            int target = (old >= 0 && COCSlotOK(occ, old, sp, cols, rows)) ? old : COCSlotFirstFree(occ, sp, cols, rows);
            if (target < 0) return NO;
            for (int k = 0; k < sp; k++) occ[target + k] = d.intValue;
            ns[d] = @(target);
        }
    }
    ns[t] = @(nc);
    _wSlots = ns;
    return YES;
}

- (void)rebuildCards {
    for (COCWidgetCard *c in _cards) [c removeFromSuperview];
    [_cards removeAllObjects];
    _wShown = 0;
    _dragIdx = -1;
    if (_wEnPref || _editing) {
        NSArray<NSNumber *> *vis = [self assignSlots];     // в выбранном варианте показываем только то, что помещается
        _wShown = (NSInteger)vis.count;
        for (NSNumber *t in vis) {
            COCWidgetCard *card = [[COCWidgetCard alloc] initWithFrame:CGRectMake(0, 0, 60, 60)];
            card.tag = t.integerValue;
            // Тон −100…+100 → серый 0…1; плотность 0…100% → альфа до 0,7 (как нижняя капсула)
            [card setFillWhite:MAX(0, MIN(1, 0.5 + 0.5 * _wTone / 100.0)) alpha:0.7 * _wOp / 100.0];
            if (@available(iOS 13.0, *)) card.layer.cornerCurve = kCACornerCurveContinuous;
            [self addSubview:card];
            [_cards addObject:card];
        }
    }
    if (_dbg) [self bringSubviewToFront:_dbg];
    [self refreshContent];
    [self setNeedsLayout];
}

#pragma mark Содержимое

- (NSAttributedString *)weatherAttrWithFont:(UIFont *)font color:(UIColor *)color {
    UIImage *img = [UIImage systemImageNamed:COCWeatherSymbol(COCWCode)];
    img = [img imageWithTintColor:color renderingMode:UIImageRenderingModeAlwaysOriginal];
    NSTextAttachment *a = [[NSTextAttachment alloc] init];
    a.image = img;
    CGFloat h = font.pointSize * 0.95;
    CGFloat w = img.size.height > 0 ? img.size.width * (h / img.size.height) : h;
    a.bounds = CGRectMake(0, -font.pointSize * 0.18, w, h);

    NSMutableAttributedString *m = [[NSMutableAttributedString alloc] initWithAttributedString:
                                    [NSAttributedString attributedStringWithAttachment:a]];
    NSString *t = [NSString stringWithFormat:@" %d°", (int)lround(COCWTemp)];
    [m appendAttributedString:[[NSAttributedString alloc] initWithString:t attributes:
        @{ NSFontAttributeName: font, NSForegroundColorAttributeName: color }]];
    return m;
}

- (void)refreshContent {
    NSDate *now = [NSDate date];

    // Ведущий ноль всегда: 0851
    _fmt.dateFormat = _use24 ? @"HH" : @"hh";
    NSString *h = [_fmt stringFromDate:now];
    _fmt.dateFormat = @"mm";
    NSString *m = [_fmt stringFromDate:now];
    _hoursV.text = h;
    _minsV.text = m;

    // Погода
    if (_showWeather || [_wList containsObject:@(COCWidgetWeather)] || [_wList containsObject:@(COCWidgetSun)])
        COCWeatherRefresh(_city);
    BOOL showW = _showWeather && COCWValid;

    // Дата / погода рядом с часами
    NSString *(^fmt)(NSString *) = ^NSString *(NSString *tpl) {
        self->_fmt.dateFormat = [NSDateFormatter dateFormatFromTemplate:tpl options:0
                                                                 locale:[NSLocale currentLocale]];
        return [self->_fmt stringFromDate:now];
    };
    NSString *dm = fmt(@"dMMM");
    NSString *wd = fmt(@"EEE");
    UIColor *col = [_tint colorWithAlphaComponent:0.92];

    if (_style == 3) {
        UIFont *f = [UIFont systemFontOfSize:18 weight:UIFontWeightRegular];
        _dateL.numberOfLines = 1;
        _dateL.attributedText = [[NSAttributedString alloc]
            initWithString:[NSString stringWithFormat:@"%@  %@", dm, wd]
                attributes:@{ NSFontAttributeName: f, NSForegroundColorAttributeName: col }];
        _weatherL.attributedText = showW ? [self weatherAttrWithFont:f color:col] : nil;
    } else {
        UIFont *f = [UIFont systemFontOfSize:20 weight:UIFontWeightMedium];
        NSDictionary *attrs = @{ NSFontAttributeName: f, NSForegroundColorAttributeName: col };
        NSMutableAttributedString *ms = [[NSMutableAttributedString alloc]
            initWithString:[NSString stringWithFormat:@"%@\n%@", dm, wd] attributes:attrs];
        if (showW) {
            [ms appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:attrs]];
            [ms appendAttributedString:[self weatherAttrWithFont:f color:col]];
        }
        NSMutableParagraphStyle *ps = [[NSMutableParagraphStyle alloc] init];
        ps.lineSpacing = 3;
        [ms addAttribute:NSParagraphStyleAttributeName value:ps range:NSMakeRange(0, ms.length)];
        _dateL.numberOfLines = 0;
        _dateL.attributedText = ms;
        _weatherL.attributedText = nil;
    }

    // Малая дата справа (как на референсе: «23 Mar / Mon / погода»), выровнена по правому краю
    {
        UIFont *f = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
        NSMutableParagraphStyle *ps = [[NSMutableParagraphStyle alloc] init];
        ps.alignment = NSTextAlignmentRight;
        ps.lineSpacing = 2;
        NSDictionary *attrs = @{ NSFontAttributeName: f, NSForegroundColorAttributeName: col,
                                 NSParagraphStyleAttributeName: ps };
        NSMutableAttributedString *ms = [[NSMutableAttributedString alloc]
            initWithString:[NSString stringWithFormat:@"%@\n%@", dm, wd] attributes:attrs];
        if (showW) {
            [ms appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:attrs]];
            NSMutableAttributedString *wa = [[self weatherAttrWithFont:f color:col] mutableCopy];
            [wa addAttribute:NSParagraphStyleAttributeName value:ps range:NSMakeRange(0, wa.length)];
            [ms appendAttributedString:wa];
        }
        _dateS.attributedText = ms;
    }

    // Содержимое виджетов: значение (малый вид) + заголовок и подпись (длинный вид)
    for (COCWidgetCard *card in _cards) {
        NSString *sym = @"star.fill", *val = @"—", *ttl = @"", *sub = @"";
        switch (card.tag) {
            case COCWidgetAlarm: {
                NSDate *ad = COCNextAlarmDate();
                sym = @"alarm.fill";
                ttl = @"Будильник";
                if (ad) {
                    _fmt.dateFormat = _use24 ? @"HH:mm" : @"h:mm";
                    val = [_fmt stringFromDate:ad];
                    NSInteger mins = (NSInteger)ceil([ad timeIntervalSinceNow] / 60.0);
                    if (mins < 1) mins = 1;
                    sub = mins >= 60 ? [NSString stringWithFormat:@"через %ld ч %ld мин", (long)(mins / 60), (long)(mins % 60)]
                                     : [NSString stringWithFormat:@"через %ld мин", (long)mins];
                } else {
                    sub = @"не заведён";
                }
                break;
            }
            case COCWidgetWeather: {
                sym = COCWValid ? COCWeatherSymbol(COCWCode) : @"cloud.fill";
                ttl = _city.length ? _city : @"Погода";
                if (COCWValid) {
                    val = [NSString stringWithFormat:@"%d°", (int)lround(COCWTemp)];
                    NSString *rng = COCWDaily ? [NSString stringWithFormat:@"\n%d° / %d°", (int)lround(COCWMin), (int)lround(COCWMax)] : @"";
                    sub = [COCWeatherText(COCWCode) stringByAppendingString:rng];
                }
                break;
            }
            case COCWidgetBattery: {
                UIDevice *dev = UIDevice.currentDevice;
                float lvl = dev.batteryLevel;
                val = lvl < 0 ? @"—" : [NSString stringWithFormat:@"%d%%", (int)roundf(lvl * 100)];
                BOOL chg = dev.batteryState == UIDeviceBatteryStateCharging ||
                           dev.batteryState == UIDeviceBatteryStateFull;
                sym = chg ? @"battery.100.bolt" : @"battery.100";
                ttl = @"Батарея";
                sub = chg ? @"заряжается" : ([NSProcessInfo processInfo].lowPowerModeEnabled ? @"эконом. режим" : @"от батареи");
                break;
            }
            case COCWidgetDate: {
                sym = @"calendar";
                val = dm;
                _fmt.dateFormat = @"EEEE";
                ttl = [_fmt stringFromDate:now];
                NSInteger wk = [[NSCalendar currentCalendar] component:NSCalendarUnitWeekOfYear fromDate:now];
                sub = [NSString stringWithFormat:@"%ld-я неделя", (long)wk];
                break;
            }
            case COCWidgetText:
                sym = @"star.fill";
                val = _txt;
                ttl = @"Заметка";
                break;
            case COCWidgetStorage: {
                sym = @"internaldrive.fill";
                ttl = @"Память";
                NSDictionary *fs = [[NSFileManager defaultManager] attributesOfFileSystemForPath:NSHomeDirectory() error:nil];
                double free = [fs[NSFileSystemFreeSize] doubleValue], total = [fs[NSFileSystemSize] doubleValue];
                if (total > 0) {
                    val = [NSString stringWithFormat:@"%d ГБ", (int)lround(free / 1e9)];
                    sub = [NSString stringWithFormat:@"свободно\nиз %d ГБ", (int)lround(total / 1e9)];
                }
                break;
            }
            case COCWidgetSun: {
                ttl = @"Солнце";
                NSDate *sr = COCWSunrise, *ss = COCWSunset;
                NSTimeZone *tz = [NSTimeZone timeZoneForSecondsFromGMT:COCWOffset];
                _fmt.dateFormat = @"HH:mm";
                NSTimeZone *oldTZ = _fmt.timeZone;
                _fmt.timeZone = tz;
                if (sr && ss) {
                    BOOL beforeRise = [now compare:sr] == NSOrderedAscending;
                    BOOL beforeSet = [now compare:ss] == NSOrderedAscending;
                    sym = (!beforeRise && beforeSet) ? @"sunset.fill" : @"sunrise.fill";
                    if (beforeRise) val = [_fmt stringFromDate:sr];
                    else if (beforeSet) val = [_fmt stringFromDate:ss];
                    else val = COCWSunriseNext ? [_fmt stringFromDate:COCWSunriseNext] : [_fmt stringFromDate:sr];
                    sub = [NSString stringWithFormat:@"Восход %@\nЗакат %@", [_fmt stringFromDate:sr], [_fmt stringFromDate:ss]];
                } else {
                    sym = @"sunrise.fill";
                }
                _fmt.timeZone = oldTZ;
                break;
            }
            case COCWidgetMoon: {
                double age, ill; int ph;
                COCMoon(now, &age, &ill, &ph);
                sym = COCMoonSymbol(ph);
                val = [NSString stringWithFormat:@"%d%%", (int)lround(ill * 100)];
                ttl = @"Луна";
                sub = COCMoonName(ph);
                break;
            }
            case COCWidgetWorld: {
                NSTimeZone *tz = _worldZone.length ? [NSTimeZone timeZoneWithName:_worldZone] : nil;
                sym = @"globe";
                ttl = @"Мировое время";
                if (tz) {
                    NSString *city = [[_worldZone componentsSeparatedByString:@"/"].lastObject
                                         stringByReplacingOccurrencesOfString:@"_" withString:@" "];
                    NSTimeZone *oldTZ = _fmt.timeZone;
                    _fmt.timeZone = tz;
                    _fmt.dateFormat = _use24 ? @"HH:mm" : @"h:mm";
                    val = [_fmt stringFromDate:now];
                    _fmt.timeZone = oldTZ;
                    NSInteger dh = ([tz secondsFromGMTForDate:now] - [[NSTimeZone localTimeZone] secondsFromGMTForDate:now]) / 60;
                    NSString *diff = dh == 0 ? @"то же время"
                                   : [NSString stringWithFormat:@"%+ld ч%@", (long)(dh / 60), (dh % 60) ? [NSString stringWithFormat:@" %ld мин", (long)labs(dh % 60)] : @""];
                    ttl = city;
                    sub = diff;
                } else {
                    sub = @"укажи пояс\nв настройках";
                }
                break;
            }
            case COCWidgetCountdown: {
                sym = @"hourglass";
                ttl = _cdTitle.length ? _cdTitle : @"Отсчёт";
                NSDateFormatter *df = [[NSDateFormatter alloc] init];
                df.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
                df.dateFormat = @"yyyy-MM-dd";
                NSDate *target = [df dateFromString:[_cdDate stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]]];
                if (target) {
                    NSCalendar *cal = [NSCalendar currentCalendar];
                    NSInteger days = [cal components:NSCalendarUnitDay
                                            fromDate:[cal startOfDayForDate:now]
                                              toDate:[cal startOfDayForDate:target] options:0].day;
                    if (days > 0) { val = [NSString stringWithFormat:@"%ld д", (long)days]; sub = @"осталось"; }
                    else if (days == 0) { val = @"Сегодня"; sub = @"наступило"; }
                    else { val = [NSString stringWithFormat:@"%ld д", (long)-days]; sub = @"прошло"; }
                } else {
                    sub = @"дата ГГГГ-ММ-ДД";
                }
                break;
            }
            case COCWidgetYear: {
                sym = @"calendar.badge.clock";
                NSCalendar *cal = [NSCalendar currentCalendar];
                NSInteger doy = [cal ordinalityOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitYear forDate:now];
                NSInteger total = [cal rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitYear forDate:now].length;
                if (total < 1) total = 365;
                val = [NSString stringWithFormat:@"%d%%", (int)lround(100.0 * doy / total)];
                ttl = [NSString stringWithFormat:@"%ld год", (long)[cal component:NSCalendarUnitYear fromDate:now]];
                sub = [NSString stringWithFormat:@"день %ld\nиз %ld", (long)doy, (long)total];
                break;
            }
        }
        [card setSymbol:sym value:val title:ttl sub:sub];
    }

    [self setNeedsLayout];
}

#pragma mark Раскладка

// Считает обе раскладки (развёрнутую и свёрнутую) по текущим настройкам и размерам подписей.
- (void)rebuildLayout {
    CGSize bs = self.bounds.size;
    _land = bs.width > bs.height + 1;
    if (_land) {
        // Горизонтально: только маленькие часы в том же стиле, по центру сверху; без виджетов и даты
        if (_editing) [self endEditingSave:NO];
        CGFloat cw = MAX(120, MIN(bs.height * 0.5, 210));
        CGFloat top = MAX(self.safeAreaInsets.top, 12) + 10;
        COCLayoutIn li;
        memset(&li, 0, sizeof(li));
        li.R = CGRectMake((bs.width - cw) / 2, top, cw / 0.34, 40);
        li.k = 1; li.smallK = 1; li.style = 1; li.n = 0;
        COCLayoutOut lo;
        COCLayoutCollapsed(&li, &lo, 0);
        _E = lo; _C = lo;
        _hasLayout = YES;
        return;
    }
    CGRect R = UIEdgeInsetsInsetRect(self.bounds, UIEdgeInsetsMake(_pT, _pL, _pB, _pR));
    R = CGRectOffset(R, _ox, _oy);
    CGFloat u = R.size.width;
    if (u < 10) { _hasLayout = NO; return; }

    CGFloat k = _size / 100.0;
    COCLayoutIn in;
    memset(&in, 0, sizeof(in));
    in.R = R;
    in.k = k;
    in.sx = k * _w / 100.0;
    in.sy = k * _h / 100.0;
    in.ws = _wScale / 100.0;
    in.smallK = 1.0;   // малые часы масштабируются вместе с размером, который задан в редакторе
    in.style = (int)_style;
    in.n = (int)MIN(_cards.count, (NSUInteger)COC_MAXW);
    for (int i = 0; i < in.n; i++) {
        NSNumber *tt = @(_cards[i].tag);
        in.lng[i] = [_wLong containsObject:tt] ? 1 : 0;
        in.slot[i] = _wSlots[tt] ? _wSlots[tt].intValue : i;
    }

    if (_style == 3) {
        in.date = [_dateL sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
        in.weather = _weatherL.attributedText.length ? [_weatherL sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)] : CGSizeZero;
    } else {
        in.date = [_dateL sizeThatFits:CGSizeMake(MAX(u * 0.5, 80), CGFLOAT_MAX)];
    }
    in.dateS = [_dateS sizeThatFits:CGSizeMake(MAX(u * 0.5, 80), CGFLOAT_MAX)];
    COCComputeLayout(&in, &_E, &_C);
    _hasLayout = YES;
}

// Ставит все элементы в положение, соответствующее прогрессу p (0 — развёрнуто, 1 — малые часы).
- (void)applyProgress:(CGFloat)p {
    if (!_hasLayout) return;
    NSInteger n = (NSInteger)MIN(_cards.count, (NSUInteger)COC_MAXW);
    COCFrame f;
    COCInterpolate(&_E, &_C, (int)_style, (int)n, p, &f);

    CGFloat op = _op / 100.0;
    [CATransaction begin];
    if (!_animLayout) [CATransaction setDisableActions:YES];   // _animLayout: рамки меняются внутри UIView-анимации

    _hoursV.frame = f.hours;
    _minsV.frame = f.mins;
    [self layoutDepthMasks];
    _hoursV.alpha = op;
    _minsV.alpha = op;

    _dateL.frame = f.date;
    _dateL.alpha = op * f.dateA;
    _dateL.hidden = (_dateL.alpha < 0.01);
    BOOL w3 = (_style == 3) && _weatherL.attributedText.length > 0;
    _weatherL.frame = f.weather;
    _weatherL.alpha = op * f.weatherA;
    _weatherL.hidden = !w3 || (_weatherL.alpha < 0.01);
    _dateS.frame = f.dateS;
    _dateS.alpha = op * f.dateSA;
    _dateS.hidden = (_dateS.alpha < 0.01);
    BOOL hideAll = _land && _landHide;
    if (_land) {
        _dateL.hidden = YES; _weatherL.hidden = YES; _dateS.hidden = YES;
    }
    _hoursV.hidden = hideAll;
    _minsV.hidden = hideAll;

    CGFloat ws = _wScale / 100.0;
    for (NSInteger i = 0; i < n; i++) {
        COCWidgetCard *c = _cards[i];
        c.hidden = _land;
        CGRect r = f.card[i];
        // Общий сдвиг блока виджетов; в малых часах виджеты возвращаются на стандартное место
        if (_style == 2) {          // сдвиг блока — только в варианте 2; в остальных виджеты стоят по ячейкам
            r.origin.x += _wOff.x * (1 - p);
            r.origin.y += _wOff.y * (1 - p);
        }
        if (i == _dragIdx) {         // этот виджет несут пальцем — он следует за ним без анимации
            r.origin = _dragOrigin;
            [self bringSubviewToFront:c];
            [UIView performWithoutAnimation:^{ c.frame = r; }];
        } else {
            c.frame = r;
        }
        CGFloat sc = _E.sq > 0 ? r.size.height / _E.sq : 1;
        c.layer.cornerRadius = MIN(_wRad * ws * sc, r.size.width / 2.0);
    }
    [CATransaction commit];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self rebuildLayout];
    [self applyProgress:_prog];
    if (_dbg) [self bringSubviewToFront:_dbg];
}

#pragma mark Редактор (двойной тап)

static void COCSetPrefObj(NSString *key, id v) {
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)v, (__bridge CFStringRef)COC_DOMAIN);
}
static void COCSetPref(NSString *key, double v) { COCSetPrefObj(key, @(v)); }

// Двойной тап вешаем на окно, а не на страницу: тогда его не перехватывают другие вьюхи
// экрана блокировки. Срабатывает только в области самих часов (см. gestureRecognizerShouldBegin).
- (void)installLongPressOn:(UIView *)host {
    [self attachLongPress];
}

- (void)attachLongPress {
    UIWindow *w = self.window;
    if (!w) return;
    if (_lp && _lp.view == w) return;
    if (_lp) [_lp.view removeGestureRecognizer:_lp];
    UITapGestureRecognizer *tp = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                         action:@selector(handleDoubleTap:)];
    tp.numberOfTapsRequired = 2;
    tp.numberOfTouchesRequired = 1;
    tp.cancelsTouchesInView = NO;
    tp.delaysTouchesEnded = NO;
    tp.delegate = self;
    [w addGestureRecognizer:tp];
    _lp = tp;
}

// Зона нажатия: цифры и дата в том виде, в каком они сейчас на экране (развёрнутые или малые)
- (CGRect)clockTouchZone {
    CGRect r = CGRectUnion(_hoursV.frame, _minsV.frame);
    if (!_dateL.hidden) r = CGRectUnion(r, _dateL.frame);
    if (!_dateS.hidden) r = CGRectUnion(r, _dateS.frame);
    return CGRectInset(r, -20, -20);
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
    if (g != _lp) return [super gestureRecognizerShouldBegin:g];
    if (!_enabled || _editing || _land || self.hidden || !self.window) return NO;
    return CGRectContainsPoint([self clockTouchZone], [g locationInView:self]);
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o {
    return YES;
}

- (void)handleDoubleTap:(UITapGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateRecognized) return;
    [self beginEditing];
}

- (void)beginEditing {
    UIView *host = self.superview;
    if (!host || _editing) return;
    _editing = YES;
    [self applyDepthMasks];   // во время правки часы видны целиком
    _editStart = CACurrentMediaTime();
    _sess[0] = _size; _sess[1] = _w; _sess[2] = _h; _sess[3] = _ox; _sess[4] = _oy;
    _sessList = [_wList copy];
    _sessLong = [_wLong copy];
    _sessSlots = [_wSlots copy];
    _sessOff = _wOff;
    _sessStyle = _style;
    _sessDigitW = _digitW;
    _profCache = [NSMutableDictionary dictionary];
    [self rebuildCards];            // в редакторе виджеты видны, даже если выключены в настройках
    [self setKeepAwake:YES];

    _editor = [[COCEditorView alloc] initWithClock:self];
    _editor.frame = host.bounds;
    _editor.alpha = 0;
    [host addSubview:_editor];
    [UIView animateWithDuration:0.25 animations:^{ self->_editor.alpha = 1; }];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];

    [self setNeedsLayout];
    [self syncLink];
    [self wake];
}

- (void)endEditingSave:(BOOL)save {
    if (!_editing) return;
    if (save) {
        // Каждый вариант часов хранит свой профиль: размер, положение, ширину цифр и виджеты
        _profCache[@(_style)] = [self snapshotProfile];
        id oldAll = COCCopyPref(@"profiles");
        NSMutableDictionary *all = [oldAll isKindOfClass:[NSDictionary class]] ? [oldAll mutableCopy] : [NSMutableDictionary dictionary];
        for (NSNumber *st in _profCache) all[[st stringValue]] = _profCache[st];
        COCSetPrefObj(@"profiles", all);
        COCSetPref(@"layout", (double)_style);
        if (!_wEnPref && _wList.count > 0) {
            _wEnPref = YES;
            COCSetPrefObj(@"widgetsEnabled", @YES);
        }
        CFPreferencesAppSynchronize((__bridge CFStringRef)COC_DOMAIN);
    } else {
        _size = _sess[0]; _w = _sess[1]; _h = _sess[2]; _ox = _sess[3]; _oy = _sess[4];
        _wList = [_sessList mutableCopy] ?: [NSMutableArray array];
        _wLong = [_sessLong mutableCopy] ?: [NSMutableSet set];
        _wSlots = [_sessSlots mutableCopy] ?: [NSMutableDictionary dictionary];
        _wOff = _sessOff;
        _style = _sessStyle;
        _digitW = _sessDigitW;
        [self updateColors];
    }
    _profCache = nil;
    _editing = NO;
    [self applyDepthMasks];
    [self setKeepAwake:NO];
    [self rebuildCards];
    COCEditorView *e = _editor;
    _editor = nil;
    [UIView animateWithDuration:0.2 animations:^{ e.alpha = 0; } completion:^(BOOL f) { [e removeFromSuperview]; }];
    [self setNeedsLayout];
    [self syncLink];
    [self wake];
}

- (CGRect)editorFrame {
    [self layoutIfNeeded];
    if (!_hasLayout) return CGRectZero;
    return CGRectUnion(_E.hours, _E.mins);
}

- (CGRect)editorDragFrame {
    CGRect f = [self editorFrame];
    if (_hasLayout && _E.date.size.width > 0) f = CGRectUnion(f, _E.date);
    return f;
}

- (void)editorSnapshot {
    _snap[0] = _size; _snap[1] = _w; _snap[2] = _h; _snap[3] = _ox; _snap[4] = _oy;
    _snapFrame = [self editorFrame];
}

- (void)editorMoveBy:(CGPoint)d {
    _ox = MAX(-600, MIN(600, _snap[3] + d.x));
    _oy = MAX(-600, MIN(900, _snap[4] + d.y));
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)editorResizeCorner:(CGPoint)c lockRatio:(BOOL)lock {
    CGRect F = _snapFrame;
    if (F.size.width < 1 || F.size.height < 1) return;
    // Вариант 3: часы стоят по центру — тянем угол, а они растут в обе стороны
    CGFloat W1 = (_style == 3) ? 2 * (c.x - CGRectGetMidX(F)) : c.x - F.origin.x;
    W1 = MAX(40, MIN(self.bounds.size.width * 1.2, W1));
    CGFloat H1 = MAX(30, c.y - F.origin.y);
    CGFloat fx = W1 / F.size.width, fy = H1 / F.size.height;
    if (lock) {
        CGFloat f = (fabs(fx - 1) > fabs(fy - 1)) ? fx : fy;
        _size = MAX(30, MIN(400, _snap[0] * f));
        _w = _snap[1]; _h = _snap[2];
    } else {
        _size = _snap[0];
        _w = MAX(30, MIN(400, _snap[1] * fx));
        _h = MAX(30, MIN(400, _snap[2] * fy));
    }
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (void)editorReset {
    _size = 100; _w = 100; _h = 100; _ox = 0; _oy = 0;
    _digitW = 1.0;
    [self updateColors];
    _wList = [@[ @0, @1 ] mutableCopy];
    [_wLong removeAllObjects];
    [_wSlots removeAllObjects];
    _wOff = CGPointZero;
    [self rebuildCards];
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

- (CGFloat)editorDigitWidth { return _digitW * 100.0; }

- (void)editorSetDigitWidth:(CGFloat)pct {
    _digitW = MAX(0.6, MIN(1.4, pct / 100.0));
    _hoursV.widthScale = _digitW;
    _minsV.widthScale = _digitW;
}

- (NSInteger)editorStyle { return _style; }

// Смена варианта часов без захода в настройки. У каждого варианта свои ячейки виджетов:
// текущие запоминаем, для нового берём то, что уже правили в этой сессии, иначе — сохранённое.
- (void)editorSetStyle:(NSInteger)st {
    if (st < 1 || st > 3 || st == _style || !_editing) return;
    _profCache[@(_style)] = [self snapshotProfile];       // что наделали в этом варианте — остаётся за ним
    _style = st;
    [self applyProfile:_profCache[@(st)] ?: COCProfileDict(st)];
    [self rebuildCards];
    [self setNeedsLayout];
    [self layoutIfNeeded];
    [self syncLink];
    [self wake];
}

#pragma mark Редактор: виджеты

- (NSInteger)editorCardCount { return (NSInteger)_cards.count; }

- (CGRect)editorCardFrameAtIndex:(NSInteger)i {
    [self layoutIfNeeded];
    return (i >= 0 && i < (NSInteger)_cards.count) ? _cards[i].frame : CGRectZero;
}

- (void)editorSnapshotWidgets {
    _cardSnap = _wOff;
}

// Все виджеты двигаются вместе; блок не должен выйти за экран
- (void)editorMoveWidgetsBy:(CGPoint)d {
    NSInteger n = MIN((NSInteger)_cards.count, (NSInteger)COC_MAXW);
    if (n == 0) return;
    CGRect u = _E.card[0];
    for (NSInteger i = 1; i < n; i++) u = CGRectUnion(u, _E.card[i]);
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    CGFloat ox = _cardSnap.x + d.x, oy = _cardSnap.y + d.y;
    ox = MAX(-CGRectGetMinX(u), MIN(W - CGRectGetMaxX(u), ox));
    oy = MAX(-CGRectGetMinY(u), MIN(H - CGRectGetMaxY(u), oy));
    _wOff = CGPointMake(ox, oy);
    [self applyProgress:_prog];
}

- (void)editorRemoveCardAtIndex:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)_cards.count) return;
    NSNumber *t = @(_cards[i].tag);
    [_wList removeObject:t];
    [_wLong removeObject:t];
    [_wSlots removeObjectForKey:t];
    [self rebuildCards];
}

- (NSArray<NSNumber *> *)editorMissingTypes {
    NSMutableArray<NSNumber *> *m = [NSMutableArray array];
    for (NSInteger t = 0; t < COC_TYPES; t++) if (![_wList containsObject:@(t)]) [m addObject:@(t)];
    return m;
}

// Есть ли место ещё для одного малого виджета в выбранном варианте
- (BOOL)editorHasRoom {
    if ((NSInteger)_wList.count >= COC_MAXW || _wShown != (NSInteger)_wList.count) return NO;
    if (_style == 2) return _wList.count < 5;
    int occ[COC_CELLS];
    [self fillOcc:occ except:nil];
    return COCSlotFirstFree(occ, 1, COCSlotCols((int)_style), COCSlotRows((int)_style)) >= 0;
}

- (void)editorAddType:(NSInteger)t {
    if (t < 0 || t >= COC_TYPES || [_wList containsObject:@(t)] || ![self editorHasRoom]) return;
    [_wList addObject:@(t)];
    [self rebuildCards];
}

#pragma mark Редактор: размер виджета (2 положения)

// В варианте 2 виджеты всегда квадраты — ручки размера там нет
- (BOOL)editorCanResize { return _style != 2; }

- (BOOL)editorIsLongAtIndex:(NSInteger)i {
    return (i >= 0 && i < (NSInteger)_cards.count) && [_wLong containsObject:@(_cards[i].tag)];
}

- (void)editorAnimateRelayout {
    [UIView animateWithDuration:0.24 delay:0
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        self->_animLayout = YES;
        [self setNeedsLayout];
        [self layoutIfNeeded];
        [self->_editor refresh];
        self->_animLayout = NO;
    } completion:nil];
}

// Меняет положение виджета (малый/длинный); соседи, которым стало тесно, переезжают в свободные ячейки.
// NO — если не получилось, тогда всё остаётся как было.
- (BOOL)editorSetLong:(BOOL)lg atIndex:(NSInteger)i {
    if (![self editorCanResize] || i < 0 || i >= (NSInteger)_cards.count) return NO;
    NSNumber *t = @(_cards[i].tag);
    if ([_wLong containsObject:t] == lg) return NO;
    NSMutableDictionary *backup = [_wSlots mutableCopy];
    if (lg) [_wLong addObject:t]; else [_wLong removeObject:t];
    if (![self slotPlaceType:t atCell:_wSlots[t].intValue]) {
        if (lg) [_wLong removeObject:t]; else [_wLong addObject:t];
        _wSlots = backup;
        return NO;
    }
    [self editorAnimateRelayout];
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight] impactOccurred];
    return YES;
}

#pragma mark Редактор: перетаскивание виджетов по ячейкам

// Варианты 1 и 3: каждый виджет двигается отдельно и встаёт в ячейку; вариант 2 двигает блок целиком
- (BOOL)editorSlotMode { return _style != 2; }

- (NSArray<NSValue *> *)editorSlotFrames {
    [self layoutIfNeeded];
    NSMutableArray *a = [NSMutableArray array];
    if (![self editorSlotMode] || !_hasLayout) return a;
    for (int c = 0; c < _E.ncell; c++) [a addObject:[NSValue valueWithCGRect:_E.cell[c]]];
    return a;
}

- (void)editorBeginDragCardAtIndex:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)_cards.count) return;
    _dragIdx = i;
    _dragStart = _cards[i].frame.origin;
    _dragOrigin = _dragStart;
    [self bringSubviewToFront:_cards[i]];
    _cards[i].layer.borderWidth = 2;                 // «взятый» виджет подсвечен рамкой
    _cards[i].layer.borderColor = [UIColor colorWithWhite:1 alpha:0.9].CGColor;
}

- (void)editorDragTranslation:(CGPoint)tr {
    if (_dragIdx < 0 || _dragIdx >= (NSInteger)_cards.count || !_hasLayout) return;
    COCWidgetCard *card = _cards[_dragIdx];
    NSNumber *t = @(card.tag);
    _dragOrigin = CGPointMake(_dragStart.x + tr.x, _dragStart.y + tr.y);

    // Ближайшая ячейка к левому верхнему «квадрату» виджета (в варианте 1 — только по вертикали)
    CGFloat sq = _E.sq;
    CGPoint pt = CGPointMake(_dragOrigin.x + sq / 2, _dragOrigin.y + sq / 2);
    int best = -1;
    CGFloat bd = CGFLOAT_MAX;
    for (int c = 0; c < _E.ncell; c++) {
        CGPoint cc = COCCenter(_E.cell[c]);
        CGFloat d = (_style == 1) ? fabs(pt.y - cc.y) : hypot(pt.x - cc.x, pt.y - cc.y);
        if (d < bd) { bd = d; best = c; }
    }
    BOOL changed = NO;
    if (best >= 0 && bd < sq * 1.1) {
        NSNumber *cur = _wSlots[t];
        int cols = COCSlotCols((int)_style), span = [self spanOfType:t];
        int col = MIN(best % cols, cols - span);
        int nc = (best / cols) * cols + MAX(col, 0);
        if (!cur || cur.intValue != nc) changed = [self slotPlaceType:t atCell:best];
    }
    if (changed) {
        [[[UISelectionFeedbackGenerator alloc] init] selectionChanged];
        [self editorAnimateRelayout];
    }
    [self applyProgress:_prog];
}

- (void)editorEndDrag {
    if (_dragIdx < 0) return;
    COCWidgetCard *card = (_dragIdx < (NSInteger)_cards.count) ? _cards[_dragIdx] : nil;
    _dragIdx = -1;
    [UIView animateWithDuration:0.22 delay:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{
        card.layer.borderWidth = 0;
        self->_animLayout = YES;
        [self setNeedsLayout];
        [self layoutIfNeeded];
        [self->_editor refresh];
        self->_animLayout = NO;
    } completion:nil];
}

#pragma mark Редактор: экран не должен гаснуть

+ (void)registerCoverSheet:(id)vc {
    COCCoverSheetVC = vc;
}

+ (void)registerListController:(id)vc {
    COCListVC = vc;
}

- (id)idleController {
    id vc = COCCoverSheetVC;
    SEL s = NSSelectorFromString(@"idleTimerController");
    return (vc && [vc respondsToSelector:s]) ? [vc performSelector:s] : nil;
}

- (void)setKeepAwake:(BOOL)on {
    id ctl = [self idleController];
    NSString *reason = @"com.coloros.clocktweak.editor";
    if (on) {
        SEL add = NSSelectorFromString(@"addIdleTimerDisabledAssertionReason:");
        if (ctl && [ctl respondsToSelector:add]) [ctl performSelector:add withObject:reason];
        [_keepTimer invalidate];
        _keepTimer = [NSTimer scheduledTimerWithTimeInterval:2.5 target:self selector:@selector(keepAwakeTick)
                                                    userInfo:nil repeats:YES];
        [self keepAwakeTick];
    } else {
        [_keepTimer invalidate];
        _keepTimer = nil;
        SEL rem = NSSelectorFromString(@"removeIdleTimerDisabledAssertionReason:");
        if (ctl && [ctl respondsToSelector:rem]) [ctl performSelector:rem withObject:reason];
    }
}

// Дополнительно «подталкиваем» таймер бездействия, а если редактор забыли открытым — через 10 минут выходим
- (void)keepAwakeTick {
    if (!_editing) { [self setKeepAwake:NO]; return; }
    if (CACurrentMediaTime() - _editStart > 600) { [self endEditingSave:NO]; return; }
    id ctl = [self idleController];
    SEL reset = NSSelectorFromString(@"resetIdleTimerIfTopMost");
    if (ctl && [ctl respondsToSelector:reset]) [ctl performSelector:reset];
    Class bc = NSClassFromString(@"SBBacklightController");
    SEL shared = NSSelectorFromString(@"sharedInstance");
    id sh = (bc && [bc respondsToSelector:shared]) ? [bc performSelector:shared] : nil;
    SEL r2 = NSSelectorFromString(@"resetLockScreenIdleTimer");
    if (sh && [sh respondsToSelector:r2]) [sh performSelector:r2];
}

#pragma mark Привод анимации

- (void)wake {
    [self updateDepth];
    _activeUntil = CACurrentMediaTime() + 0.8;
    if (_link) _link.preferredFramesPerSecond = 0;
    else [self syncLink];
}

// Включает/выключает CADisplayLink в зависимости от того, нужен ли он сейчас.
- (void)syncLink {
    BOOL need = self.window && _enabled && (_cEnabled || _cForce || _editing);
    if (need && !_link) {
        COCLinkProxy *proxy = [[COCLinkProxy alloc] initWithTarget:self];
        _link = [CADisplayLink displayLinkWithTarget:proxy selector:@selector(fire:)];
        [_link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
        _lastTS = 0;
        _activeUntil = CACurrentMediaTime() + 1.0;
    } else if (!need && _link) {
        [_link invalidate];
        _link = nil;
        _lastTS = 0;
    }
    if (!need && _prog != 0) {
        _prog = 0; _vel = 0; _target = 0;
        [self applyProgress:0];
    }
    if (!need && _dbg) _dbg.hidden = YES;
}

// Цель сжатия по геометрии ячеек уведомлений на экране. Возвращает прогресс 0…1 и признак,
// что список сейчас ведёт палец (касание, перетаскивание или инерция прокрутки).
- (void)measureTarget:(CGFloat *)target interactive:(BOOL *)inter {
    *target = 0;
    *inter = NO;
    UIWindow *win = self.window;
    if (!win) return;
    CGFloat H = win.bounds.size.height;
    if (H < 100) H = self.bounds.size.height;

    UIView *hint = COCListHint;
    NSArray<UIView *> *cells;
    NSMutableArray<UIView *> *labs = nil;
    CFTimeInterval now = CACurrentMediaTime();
    if (hint && hint.window == win) {
        NSMutableArray *found = [NSMutableArray array];
        labs = [NSMutableArray array];
        int budget = 600;
        if (COCIsNotifCell(hint)) [found addObject:hint];
        else COCCollectCells(hint, 0, &budget, self, found, labs);
        cells = found;
        _src = @"list";
    } else {
        // Подсказки нет — сканируем всё окно, но не чаще 4 раз в секунду (в покое)
        BOOL stale = (now - _lastScan) > (now < _activeUntil ? 0.12 : 0.25);
        if (stale) {
            _lastScan = now;
            NSMutableArray *found = [NSMutableArray array];
            int budget = 2500;
            COCCollectCells(win, 0, &budget, self, found, nil);
            _cells = found;
        }
        cells = _cells;
        _src = @"window";
    }

    CGFloat top = CGFLOAT_MAX;
    NSInteger count = 0;
    for (UIView *c in cells) {
        if (!c.window) continue;
        CGRect r; CGFloat a;
        if (!COCPresentedRect(c, win.layer, &r, &a)) continue;
        if (a < 0.05 || r.size.height < 20) continue;
        if (r.origin.y >= H - 1 || CGRectGetMaxY(r) <= 0) continue;
        count++;
        if (r.origin.y < top) top = r.origin.y;

        UIView *p = c.superview;
        while (p && ![p isKindOfClass:[UIScrollView class]]) p = p.superview;
        UIScrollView *sv = (UIScrollView *)p;
        if (sv && (sv.isTracking || sv.isDragging || sv.isDecelerating)) *inter = YES;
    }
    // Нет ячеек, но на экране есть надпись списка («Нет прошлых уведомлений») — тоже считаем «уведомлениями»
    NSInteger lcount = 0;
    NSString *names = nil;
    if (count == 0) {
        for (UIView *l in labs) {
            if (!l.window) continue;
            CGRect r; CGFloat a;
            if (!COCPresentedRect(l, win.layer, &r, &a)) continue;
            if (a < 0.05 || r.size.height < 8 || r.size.width < 8) continue;
            if (r.origin.y >= H - 1 || CGRectGetMaxY(r) <= 0) continue;
            lcount++;
            if (lcount <= 2) {
                NSString *nm = NSStringFromClass([l class]);
                names = names ? [names stringByAppendingFormat:@",%@", nm] : nm;
            }
            if (r.origin.y < top) top = r.origin.y;
            UIView *p = l.superview;
            while (p && ![p isKindOfClass:[UIScrollView class]]) p = p.superview;
            UIScrollView *sv = (UIScrollView *)p;
            if (sv && (sv.isTracking || sv.isDragging || sv.isDecelerating)) *inter = YES;
        }
        count = lcount;
    }
    _labelCount = lcount;
    _lblNames = names;
    _cellCount = count;
    _topSeen = (count > 0) ? top : -1;
    if (count > 0) *target = COCCollapseTarget(top, H, _cDist);

    // Список истории вытягивается скроллом: следим за смещением его scroll view и за флагом «история раскрыта»
    id lvc = COCListVC;
    UIScrollView *sv = COCKV(lvc, @"notificationListScrollView");
    if (![sv isKindOfClass:[UIScrollView class]]) sv = nil;
    id hv = COCKV(lvc, @"historyWasRevealed");
    BOOL hist = [hv respondsToSelector:@selector(boolValue)] ? [hv boolValue] : NO;
    _histFlag = hist;
    _scrollD = 0;
    if (sv) {
        CGFloat off = sv.contentOffset.y + sv.adjustedContentInset.top;
        BOOL moving = sv.isTracking || sv.isDecelerating;
        if (!_scrollHaveBase || (!hist && !moving)) { _scrollBase = off; _scrollHaveBase = YES; }
        _scrollD = fabs(off - _scrollBase);
        if (count == 0 && _scrollD > 8) {
            CGFloat t = COCClamp01(_scrollD / _cDist);
            if (t > *target) *target = t;
            if (moving) *inter = YES;
        }
    } else if (count == 0 && hist) {
        *target = 1;
    }
}

- (void)displayTick:(CADisplayLink *)link {
    if (!self.window) { [self syncLink]; return; }
    CFTimeInterval ts = link.timestamp;
    CFTimeInterval dt = (_lastTS > 0) ? ts - _lastTS : 0;
    BOOL first = (_lastTS <= 0) || dt > 1.0;
    _lastTS = ts;
    if (dt > 0.1) dt = 0.1;

    CGFloat target = 0;
    BOOL inter = NO;
    [self measureTarget:&target interactive:&inter];
    if (_cForce) target = 1;
    if (!_cEnabled && !_cForce) target = 0;
    if (_editing) target = 0;
    _target = target;
    _inter = inter;

    CGFloat before = _prog;
    if (first || inter) {
        // Первый показ — без анимации; когда список ведёт палец — следуем точно за ним
        _prog = target;
        _vel = 0;
    } else {
        // Критически демпфированная пружина: мягкий разгон и посадка без перелёта (~0.9 с при 100%)
        CGFloat om = (10.0 / 1.5) * _cSpeed / 100.0;
        int steps = MAX(1, (int)ceil(dt * 120.0));
        CGFloat h = dt / steps;
        for (int i = 0; i < steps; i++) {
            CGFloat a = -2 * om * _vel - om * om * (_prog - target);
            _vel += a * h;
            _prog += _vel * h;
        }
        if (fabs(_prog - target) < 0.0004 && fabs(_vel) < 0.002) { _prog = target; _vel = 0; }
        _prog = COCClamp01(_prog);
    }
    if (first || fabs(_prog - before) > 1e-5) [self applyProgress:_prog];

    // В покое опрашиваем реже, при движении — на полной частоте
    CFTimeInterval now = CACurrentMediaTime();
    if (inter || fabs(_prog - _target) > 0.0004 || fabs(_vel) > 0.001) _activeUntil = now + 0.5;
    NSInteger fps = (now < _activeUntil) ? 0 : 15;
    if (link.preferredFramesPerSecond != fps) link.preferredFramesPerSecond = fps;

    [self updateDebug];
}

- (void)updateDebug {
    if (!_debug) { _dbg.hidden = YES; return; }
    if (!_dbg) {
        _dbg = [[UILabel alloc] init];
        _dbg.numberOfLines = 3;
        _dbg.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightRegular];
        _dbg.textColor = [UIColor greenColor];
        _dbg.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
        [self addSubview:_dbg];
    }
    _dbg.hidden = NO;
    _dbg.text = [NSString stringWithFormat:@"cells %ld (lbl %ld)  top %.0f  src %@\nprog %.2f  tgt %.2f  %@\nhist %d  scrollD %.0f  %@",
                 (long)_cellCount, (long)_labelCount, _topSeen, _src ?: @"-", _prog, _target, _inter ? @"FINGER" : @"spring",
                 _histFlag, _scrollD, _lblNames ?: @""];
    _dbg.frame = CGRectMake(8, 44, MIN(self.bounds.size.width - 16, 300), 44);
    [self bringSubviewToFront:_dbg];
}

@end
