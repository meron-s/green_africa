import React from 'react';
import { PageSkeleton } from '../components/Skeletons';

const Loading = ({ variant = 'detail' }) => <PageSkeleton variant={variant} />;

export default Loading;
