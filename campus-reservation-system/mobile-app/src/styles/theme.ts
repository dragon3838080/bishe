export const theme = {
  colors: {
    primary: '#667eea',
    primaryDark: '#5a67d8',
    secondary: '#764ba2',
    accent: '#ff6b35',
    
    // 背景色
    background: '#f8f8f8',
    surface: '#ffffff',
    card: '#ffffff',
    
    // 文本色
    text: '#333333',
    textSecondary: '#666666',
    textMuted: '#999999',
    textLight: '#ffffff',
    
    // 状态色
    success: '#28a745',
    warning: '#ffc107',
    error: '#dc3545',
    info: '#17a2b8',
    
    // 边框和分割线
    border: '#e0e0e0',
    divider: '#f0f0f0',
    
    // 透明度
    overlay: 'rgba(0, 0, 0, 0.5)',
    shadow: 'rgba(0, 0, 0, 0.1)',
  },
  
  spacing: {
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    xxl: 48,
  },
  
  borderRadius: {
    sm: 4,
    md: 8,
    lg: 12,
    xl: 16,
    xxl: 24,
    round: 50,
  },
  
  fontSize: {
    xs: 12,
    sm: 14,
    md: 16,
    lg: 18,
    xl: 20,
    xxl: 24,
    xxxl: 32,
  },
  
  fontWeight: {
    normal: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
  },
  
  shadows: {
    small: {
      shadowColor: '#000',
      shadowOffset: {
        width: 0,
        height: 2,
      },
      shadowOpacity: 0.1,
      shadowRadius: 3.84,
      elevation: 5,
    },
    medium: {
      shadowColor: '#000',
      shadowOffset: {
        width: 0,
        height: 4,
      },
      shadowOpacity: 0.15,
      shadowRadius: 6.27,
      elevation: 10,
    },
    large: {
      shadowColor: '#000',
      shadowOffset: {
        width: 0,
        height: 8,
      },
      shadowOpacity: 0.2,
      shadowRadius: 10.32,
      elevation: 16,
    },
  },
  
  gradients: {
    primary: ['#667eea', '#764ba2'],
    secondary: ['#ff6b35', '#f7931e'],
    success: ['#56ab2f', '#a8e6cf'],
    warm: ['#ff9a9e', '#fecfef'],
    cool: ['#a8edea', '#fed6e3'],
  },
};

export type Theme = typeof theme;
